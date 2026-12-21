package http

import (
	"errors"
	"io"
	"net/http"
	"path/filepath"
	"strconv"
	"strings"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/go-chi/chi/v5"
)

const (
	// DefaultBackupRateLimitPerMinute caps Cloud Vault upload/download calls to 10/min per client.
	DefaultBackupRateLimitPerMinute = 10
	maxMultipartUploadBytes         = domain.MaxBackupSizeBytes + (64 * 1024)
	multipartMemoryThresholdBytes   = 256 * 1024
)

// BackupHandler exposes the Zero-Knowledge Cloud Vault REST API endpoints.
type BackupHandler struct {
	service port.BackupService
}

// NewBackupHandler creates a BackupHandler backed by port.BackupService.
func NewBackupHandler(service port.BackupService) *BackupHandler {
	return &BackupHandler{service: service}
}

// Upload handles POST /api/v1/backups/upload (multipart/form-data: file, schema_version, device_hint).
func (h *BackupHandler) Upload(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	r.Body = http.MaxBytesReader(w, r.Body, maxMultipartUploadBytes)
	if err := r.ParseMultipartForm(multipartMemoryThresholdBytes); err != nil {
		var maxBytesErr *http.MaxBytesError
		if errors.As(err, &maxBytesErr) {
			WriteError(w, http.StatusRequestEntityTooLarge, "payload_too_large", "Backup archive exceeds maximum 10 MB limit")
			return
		}
		WriteError(w, http.StatusBadRequest, "invalid_multipart", "Request must be valid multipart/form-data")
		return
	}
	if r.MultipartForm != nil {
		defer func() {
			_ = r.MultipartForm.RemoveAll()
		}()
	}

	file, header, err := r.FormFile("file")
	if err != nil {
		WriteError(w, http.StatusBadRequest, "missing_file", "Multipart field 'file' (.svrxbk) is required")
		return
	}
	defer func() {
		_ = file.Close()
	}()

	schemaVersion := int32(7)
	if rawSchema := strings.TrimSpace(r.FormValue("schema_version")); rawSchema != "" {
		parsed, parseErr := strconv.ParseInt(rawSchema, 10, 32)
		if parseErr != nil || parsed < 1 {
			WriteError(w, http.StatusBadRequest, "validation_error", "Field 'schema_version' must be a positive integer")
			return
		}
		schemaVersion = int32(parsed)
	}

	fileName := "savoryx_backup.svrxbk"
	if header != nil && strings.TrimSpace(header.Filename) != "" {
		fileName = filepath.Base(strings.TrimSpace(header.Filename))
	}

	snapshot, err := h.service.UploadSnapshot(r.Context(), domain.BackupUploadInput{
		DeviceID:      deviceID,
		FileName:      fileName,
		SchemaVersion: schemaVersion,
		DeviceHint:    strings.TrimSpace(r.FormValue("device_hint")),
		Content:       file,
	})
	if err != nil {
		writeBackupError(w, err)
		return
	}

	WriteJSON(w, http.StatusCreated, snapshot)
}

// ListSnapshots handles GET /api/v1/backups/snapshots.
func (h *BackupHandler) ListSnapshots(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	snapshots, err := h.service.ListSnapshots(r.Context(), deviceID)
	if err != nil {
		writeBackupError(w, err)
		return
	}
	if snapshots == nil {
		snapshots = []*domain.BackupSnapshot{}
	}

	WriteJSON(w, http.StatusOK, snapshots)
}

// DownloadSnapshot handles GET /api/v1/backups/download/{id}.
func (h *BackupHandler) DownloadSnapshot(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	snapshotID, err := domain.ParseUUID(strings.TrimSpace(chi.URLParam(r, "id")))
	if err != nil {
		WriteError(w, http.StatusBadRequest, "validation_error", "Invalid snapshot UUID")
		return
	}

	snap, rc, err := h.service.DownloadSnapshot(r.Context(), deviceID, snapshotID)
	if err != nil {
		writeBackupError(w, err)
		return
	}
	defer func() {
		_ = rc.Close()
	}()

	safeName := filepath.Base(snap.FileName)
	w.Header().Set("Content-Type", "application/octet-stream")
	w.Header().Set("X-Backup-SHA256", snap.ChecksumSHA256)
	w.Header().Set("Content-Disposition", `attachment; filename="`+safeName+`"`)
	if snap.FileSizeBytes > 0 {
		w.Header().Set("Content-Length", strconv.FormatInt(snap.FileSizeBytes, 10))
	}
	w.WriteHeader(http.StatusOK)
	_, _ = io.Copy(w, rc)
}

// DeleteSnapshot handles DELETE /api/v1/backups/{id}.
func (h *BackupHandler) DeleteSnapshot(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	snapshotID, err := domain.ParseUUID(strings.TrimSpace(chi.URLParam(r, "id")))
	if err != nil {
		WriteError(w, http.StatusBadRequest, "validation_error", "Invalid snapshot UUID")
		return
	}

	if err := h.service.DeleteSnapshot(r.Context(), deviceID, snapshotID); err != nil {
		writeBackupError(w, err)
		return
	}

	w.WriteHeader(http.StatusNoContent)
}

func writeBackupError(w http.ResponseWriter, err error) {
	switch {
	case errors.Is(err, domain.ErrCloudRequiresEncryption):
		WriteError(w, http.StatusUnprocessableEntity, "cloud_encryption_required", domain.ErrCloudRequiresEncryption.Error())
	case errors.Is(err, domain.ErrInvalidMagicHeader):
		WriteError(w, http.StatusBadRequest, "invalid_backup_header", domain.ErrInvalidMagicHeader.Error())
	case errors.Is(err, domain.ErrBackupTooLarge):
		WriteError(w, http.StatusRequestEntityTooLarge, "payload_too_large", domain.ErrBackupTooLarge.Error())
	case errors.Is(err, domain.ErrSnapshotNotFound):
		WriteError(w, http.StatusNotFound, "not_found", domain.ErrSnapshotNotFound.Error())
	default:
		WriteDomainError(w, err)
	}
}
