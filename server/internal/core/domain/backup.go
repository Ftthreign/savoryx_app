package domain

import (
	"fmt"
	"io"
	"strings"
	"time"
)

// SVRXBK01 binary container constants shared with the Flutter mobile codec.
const (
	BackupMagicHeader          = "SVRXBK01"
	BackupHeaderPrefixLength   = 9  // 8-byte ASCII magic + 1-byte encryption flag
	BackupHeaderLength         = 53 // 8 magic + 1 flag + 16 salt + 12 nonce + 16 GCM tag
	BackupFlagPlain            = byte(0x00)
	BackupFlagEncrypted        = byte(0x01)
	MinBackupSizeBytes         = int64(54)               // 53-byte header + >=1 payload byte
	MaxBackupSizeBytes         = int64(10 * 1024 * 1024) // 10 MB hard cap
	MaxCloudSnapshotsPerDevice = 3
)

// BackupSnapshot represents one encrypted .svrxbk snapshot stored in Cloud Vault.
type BackupSnapshot struct {
	ID             UUID      `json:"id"`
	DeviceID       UUID      `json:"device_id"`
	FileName       string    `json:"file_name"`
	StoragePath    string    `json:"-"`
	FileSizeBytes  int64     `json:"file_size_bytes"`
	SchemaVersion  int32     `json:"schema_version"`
	ChecksumSHA256 string    `json:"checksum_sha256"`
	DeviceHint     string    `json:"device_hint"`
	CreatedAt      time.Time `json:"created_at"`
}

// Validate checks domain invariants on a BackupSnapshot before persistence.
func (s *BackupSnapshot) Validate() error {
	if s == nil {
		return fmt.Errorf("%w: backup snapshot is nil", ErrInvalidInput)
	}
	if s.ID.IsZero() {
		return fmt.Errorf("%w: snapshot id is required", ErrInvalidInput)
	}
	if s.DeviceID.IsZero() {
		return fmt.Errorf("%w: device_id is required", ErrInvalidInput)
	}
	if strings.TrimSpace(s.FileName) == "" {
		return fmt.Errorf("%w: file_name is required", ErrInvalidInput)
	}
	if s.FileSizeBytes < MinBackupSizeBytes || s.FileSizeBytes > MaxBackupSizeBytes {
		return fmt.Errorf("%w: file_size_bytes must be between %d and %d", ErrBackupTooLarge, MinBackupSizeBytes, MaxBackupSizeBytes)
	}
	if s.SchemaVersion < 1 {
		return fmt.Errorf("%w: schema_version must be >= 1", ErrInvalidInput)
	}
	if len(strings.TrimSpace(s.ChecksumSHA256)) != 64 {
		return fmt.Errorf("%w: checksum_sha256 must be 64 hex characters", ErrInvalidInput)
	}
	return nil
}

// BackupUploadInput encapsulates the stream and metadata for uploading a Cloud Vault snapshot.
type BackupUploadInput struct {
	DeviceID      UUID
	FileName      string
	SchemaVersion int32
	DeviceHint    string
	Content       io.Reader
}

// StoredBlobResult describes a validated blob written to disk in a single streaming pass.
type StoredBlobResult struct {
	StoragePath    string
	FileSizeBytes  int64
	ChecksumSHA256 string
}

// ValidateCloudBackupHeaderPrefix enforces the SVRXBK01 magic header and
// Zero-Knowledge mandatory encryption flag (0x01) on the first 9 stream bytes.
func ValidateCloudBackupHeaderPrefix(prefix []byte) error {
	if len(prefix) < BackupHeaderPrefixLength {
		return fmt.Errorf("%w: header prefix truncated (%d bytes)", ErrInvalidMagicHeader, len(prefix))
	}
	if string(prefix[:8]) != BackupMagicHeader {
		return fmt.Errorf("%w: expected %q", ErrInvalidMagicHeader, BackupMagicHeader)
	}
	switch prefix[8] {
	case BackupFlagEncrypted:
		return nil
	case BackupFlagPlain:
		return ErrCloudRequiresEncryption
	default:
		return fmt.Errorf("%w: unsupported encryption flag 0x%02x", ErrInvalidMagicHeader, prefix[8])
	}
}
