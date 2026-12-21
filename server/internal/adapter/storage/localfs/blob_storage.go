package localfs

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
)

const (
	// DefaultBaseDir is the production VPS directory for encrypted Cloud Vault blobs.
	DefaultBaseDir = "/var/lib/savoryx/backups"
	// DirPerm restricts per-device backup directories to owner-only access (rwx------).
	DirPerm os.FileMode = 0o700
	// FilePerm restricts stored .svrxbk archives to owner read/write only (rw-------).
	FilePerm os.FileMode = 0o600
)

// BlobStorage implements port.BlobStoragePort using isolated local filesystem
// directories ({baseDir}/{device_id}/{snapshot_id}.svrxbk) with strict path
// traversal guards and 0700/0600 permissions.
type BlobStorage struct {
	baseDir string
}

// NewBlobStorage initializes a LocalFS BlobStorage rooted at baseDir.
func NewBlobStorage(baseDir string) (*BlobStorage, error) {
	trimmed := strings.TrimSpace(baseDir)
	if trimmed == "" {
		trimmed = DefaultBaseDir
	}

	absBase, err := filepath.Abs(filepath.Clean(trimmed))
	if err != nil {
		return nil, fmt.Errorf("failed to resolve backup base directory: %w", err)
	}

	if err := os.MkdirAll(absBase, DirPerm); err != nil {
		return nil, fmt.Errorf("failed to create backup base directory: %w", err)
	}

	return &BlobStorage{baseDir: absBase}, nil
}

// BaseDir returns the canonical absolute root directory managed by BlobStorage.
func (s *BlobStorage) BaseDir() string {
	return s.baseDir
}

// SafeJoin resolves relPath strictly beneath s.baseDir, rejecting path
// traversal attempts (../, absolute paths, or null bytes).
func (s *BlobStorage) SafeJoin(relPath string) (string, error) {
	if strings.TrimSpace(relPath) == "" || strings.ContainsRune(relPath, '\x00') {
		return "", fmt.Errorf("%w: invalid storage relative path", domain.ErrInvalidInput)
	}
	if filepath.IsAbs(relPath) || strings.HasPrefix(relPath, "/") || strings.HasPrefix(relPath, `\`) {
		return "", fmt.Errorf("%w: absolute paths are forbidden", domain.ErrInvalidInput)
	}

	cleaned := filepath.Clean(relPath)
	candidate := filepath.Join(s.baseDir, cleaned)
	rel, err := filepath.Rel(s.baseDir, candidate)
	if err != nil {
		return "", fmt.Errorf("%w: failed to verify storage path containment", domain.ErrInvalidInput)
	}
	if rel == "." || rel == ".." || strings.HasPrefix(rel, ".."+string(filepath.Separator)) || filepath.IsAbs(rel) {
		return "", fmt.Errorf("%w: path traversal detected", domain.ErrInvalidInput)
	}
	return candidate, nil
}

// ResolveSnapshotPath computes the isolated path {baseDir}/{device_id}/{snapshot_id}.svrxbk.
func (s *BlobStorage) ResolveSnapshotPath(deviceID, snapshotID domain.UUID) (string, error) {
	if deviceID.IsZero() || snapshotID.IsZero() {
		return "", fmt.Errorf("%w: device_id and snapshot_id must be non-zero UUIDs", domain.ErrInvalidInput)
	}
	rel := filepath.Join(deviceID.String(), snapshotID.String()+".svrxbk")
	return s.SafeJoin(rel)
}

// SaveStream writes r atomically into {baseDir}/{device_id}/{snapshot_id}.svrxbk
// while computing its SHA-256 checksum and byte length.
func (s *BlobStorage) SaveStream(
	ctx context.Context,
	deviceID, snapshotID domain.UUID,
	r io.Reader,
) (*domain.StoredBlobResult, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}
	if r == nil {
		return nil, fmt.Errorf("%w: backup stream reader is nil", domain.ErrInvalidInput)
	}

	targetPath, err := s.ResolveSnapshotPath(deviceID, snapshotID)
	if err != nil {
		return nil, err
	}

	deviceDir := filepath.Dir(targetPath)
	if err := os.MkdirAll(deviceDir, DirPerm); err != nil {
		return nil, fmt.Errorf("failed to create device backup directory: %w", err)
	}

	tmpFile, err := os.CreateTemp(deviceDir, ".upload-*.tmp")
	if err != nil {
		return nil, fmt.Errorf("failed to create temporary backup file: %w", err)
	}
	tmpPath := tmpFile.Name()
	committed := false
	defer func() {
		if !committed {
			_ = tmpFile.Close()
			_ = os.Remove(tmpPath)
		}
	}()

	hasher := sha256.New()
	written, err := io.Copy(io.MultiWriter(tmpFile, hasher), r)
	if err != nil {
		return nil, fmt.Errorf("failed to stream backup blob to disk: %w", err)
	}
	if err := tmpFile.Sync(); err != nil {
		return nil, fmt.Errorf("failed to fsync backup blob: %w", err)
	}
	if err := tmpFile.Close(); err != nil {
		return nil, fmt.Errorf("failed to close temporary backup file: %w", err)
	}
	if err := os.Chmod(tmpPath, FilePerm); err != nil {
		return nil, fmt.Errorf("failed to restrict backup file permissions: %w", err)
	}
	if err := os.Rename(tmpPath, targetPath); err != nil {
		return nil, fmt.Errorf("failed to finalize backup blob file: %w", err)
	}
	committed = true

	return &domain.StoredBlobResult{
		StoragePath:    targetPath,
		FileSizeBytes:  written,
		ChecksumSHA256: hex.EncodeToString(hasher.Sum(nil)),
	}, nil
}

// Open opens a stored .svrxbk snapshot for streaming download.
func (s *BlobStorage) Open(
	ctx context.Context,
	deviceID, snapshotID domain.UUID,
) (io.ReadCloser, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}
	targetPath, err := s.ResolveSnapshotPath(deviceID, snapshotID)
	if err != nil {
		return nil, err
	}

	f, err := os.Open(targetPath)
	if err != nil {
		if errors.Is(err, os.ErrNotExist) {
			return nil, fmt.Errorf("backup blob missing on disk: %w", domain.ErrSnapshotNotFound)
		}
		return nil, fmt.Errorf("failed to open backup blob: %w", err)
	}
	return f, nil
}

// Delete removes a stored .svrxbk snapshot from disk (idempotent if already absent).
func (s *BlobStorage) Delete(
	ctx context.Context,
	deviceID, snapshotID domain.UUID,
) error {
	if err := ctx.Err(); err != nil {
		return err
	}
	targetPath, err := s.ResolveSnapshotPath(deviceID, snapshotID)
	if err != nil {
		return err
	}

	if err := os.Remove(targetPath); err != nil && !errors.Is(err, os.ErrNotExist) {
		return fmt.Errorf("failed to delete backup blob: %w", err)
	}
	return nil
}

// Exists reports whether the .svrxbk file exists on disk.
func (s *BlobStorage) Exists(
	ctx context.Context,
	deviceID, snapshotID domain.UUID,
) (bool, error) {
	if err := ctx.Err(); err != nil {
		return false, err
	}
	targetPath, err := s.ResolveSnapshotPath(deviceID, snapshotID)
	if err != nil {
		return false, err
	}

	_, err = os.Stat(targetPath)
	if err == nil {
		return true, nil
	}
	if errors.Is(err, os.ErrNotExist) {
		return false, nil
	}
	return false, fmt.Errorf("failed to stat backup blob: %w", err)
}

var _ port.BlobStoragePort = (*BlobStorage)(nil)
