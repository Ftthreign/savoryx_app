package http_test

import (
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"io"
	"log/slog"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"slices"
	"sync"
	"testing"
	"time"

	httpAdapter "github.com/ftthreign/savoryx_app/server/internal/adapter/handler/http"
	logAdapter "github.com/ftthreign/savoryx_app/server/internal/adapter/log"
	"github.com/ftthreign/savoryx_app/server/internal/adapter/security"
	"github.com/ftthreign/savoryx_app/server/internal/adapter/storage/localfs"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/core/service"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

type memBackupRepo struct {
	mu    sync.Mutex
	items []*domain.BackupSnapshot
	clock time.Time
}

func (r *memBackupRepo) LockDeviceForBackup(_ context.Context, _ domain.UUID) error { return nil }

func (r *memBackupRepo) CreateSnapshot(_ context.Context, s *domain.BackupSnapshot) (*domain.BackupSnapshot, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.clock = r.clock.Add(time.Second)
	cp := *s
	cp.CreatedAt = r.clock
	r.items = append(r.items, &cp)
	return &cp, nil
}

func (r *memBackupRepo) ListSnapshotsByDevice(_ context.Context, devID domain.UUID) ([]*domain.BackupSnapshot, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*domain.BackupSnapshot
	for _, s := range r.items {
		if s.DeviceID == devID {
			cp := *s
			out = append(out, &cp)
		}
	}
	slices.SortFunc(out, func(a, b *domain.BackupSnapshot) int { return b.CreatedAt.Compare(a.CreatedAt) })
	return out, nil
}

func (r *memBackupRepo) GetOldestSnapshotsByDevice(_ context.Context, devID domain.UUID) ([]*domain.BackupSnapshot, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*domain.BackupSnapshot
	for _, s := range r.items {
		if s.DeviceID == devID {
			cp := *s
			out = append(out, &cp)
		}
	}
	slices.SortFunc(out, func(a, b *domain.BackupSnapshot) int { return a.CreatedAt.Compare(b.CreatedAt) })
	return out, nil
}

func (r *memBackupRepo) GetSnapshotByID(_ context.Context, devID, snapID domain.UUID) (*domain.BackupSnapshot, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	for _, s := range r.items {
		if s.DeviceID == devID && s.ID == snapID {
			cp := *s
			return &cp, nil
		}
	}
	return nil, domain.ErrSnapshotNotFound
}

func (r *memBackupRepo) DeleteSnapshotByID(_ context.Context, devID, snapID domain.UUID) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	for i, s := range r.items {
		if s.DeviceID == devID && s.ID == snapID {
			r.items = append(r.items[:i], r.items[i+1:]...)
			return nil
		}
	}
	return domain.ErrSnapshotNotFound
}

func buildMultipartUploadRequest(t *testing.T, token, fileName string, payload []byte) *http.Request {
	t.Helper()
	var body bytes.Buffer
	writer := multipart.NewWriter(&body)

	part, err := writer.CreateFormFile("file", fileName)
	require.NoError(t, err)
	_, err = part.Write(payload)
	require.NoError(t, err)
	require.NoError(t, writer.WriteField("schema_version", "7"))
	require.NoError(t, writer.WriteField("device_hint", "Pixel 8"))
	require.NoError(t, writer.Close())

	req := httptest.NewRequest(http.MethodPost, "/api/v1/backups/upload", &body)
	req.Header.Set("Content-Type", writer.FormDataContentType())
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}
	return req
}

func TestBackupHandler_EndToEndCloudVaultFlow(t *testing.T) {
	tokenMgr, err := security.NewPasetoTokenManager("0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef")
	require.NoError(t, err)

	deviceID := domain.NewUUIDv7()
	token, err := tokenMgr.GenerateDeviceToken(deviceID, time.Hour)
	require.NoError(t, err)

	blobStorage, err := localfs.NewBlobStorage(t.TempDir())
	require.NoError(t, err)
	repo := &memBackupRepo{clock: time.Date(2026, 12, 21, 15, 0, 0, 0, time.UTC)}
	backupSvc := service.NewBackupService(repo, blobStorage, nil)

	logger := logAdapter.NewMaskedLogger(io.Discard, slog.LevelError)
	router := httpAdapter.SetupRouter(
		logger,
		service.NewHealthService(noopPinger{}),
		"1.0.0",
		"test",
		httpAdapter.WithTokenManager(tokenMgr),
		httpAdapter.WithBackupService(backupSvc),
	)

	validPayload := make([]byte, domain.BackupHeaderLength+128)
	copy(validPayload[:8], domain.BackupMagicHeader)
	validPayload[8] = domain.BackupFlagEncrypted
	for i := 9; i < len(validPayload); i++ {
		validPayload[i] = byte(i)
	}
	expectedSha := sha256.Sum256(validPayload)

	// 1. Unauthorized without token -> 401
	unauthRec := httptest.NewRecorder()
	router.ServeHTTP(unauthRec, buildMultipartUploadRequest(t, "", "unauth.svrxbk", validPayload))
	assert.Equal(t, http.StatusUnauthorized, unauthRec.Code)

	// 2. Unencrypted (0x00) -> 422 Unprocessable Entity (Zero-Knowledge guard)
	plainPayload := append([]byte(nil), validPayload...)
	plainPayload[8] = domain.BackupFlagPlain
	plainRec := httptest.NewRecorder()
	router.ServeHTTP(plainRec, buildMultipartUploadRequest(t, token, "plain.svrxbk", plainPayload))
	assert.Equal(t, http.StatusUnprocessableEntity, plainRec.Code)

	// 3. Invalid magic header -> 400 Bad Request
	badMagic := append([]byte(nil), validPayload...)
	copy(badMagic[:8], "BADMAGIC")
	badRec := httptest.NewRecorder()
	router.ServeHTTP(badRec, buildMultipartUploadRequest(t, token, "bad.svrxbk", badMagic))
	assert.Equal(t, http.StatusBadRequest, badRec.Code)

	// 4. Valid encrypted (0x01) upload -> 201 Created
	uploadRec := httptest.NewRecorder()
	router.ServeHTTP(uploadRec, buildMultipartUploadRequest(t, token, "vault_1.svrxbk", validPayload))
	require.Equal(t, http.StatusCreated, uploadRec.Code)

	var uploadEnv struct {
		Data domain.BackupSnapshot `json:"data"`
	}
	require.NoError(t, json.Unmarshal(uploadRec.Body.Bytes(), &uploadEnv))
	snapID := uploadEnv.Data.ID.String()
	assert.Equal(t, hex.EncodeToString(expectedSha[:]), uploadEnv.Data.ChecksumSHA256)

	// 5. GET /api/v1/backups/snapshots -> 200 OK with 1 snapshot
	listReq := httptest.NewRequest(http.MethodGet, "/api/v1/backups/snapshots", nil)
	listReq.Header.Set("Authorization", "Bearer "+token)
	listRec := httptest.NewRecorder()
	router.ServeHTTP(listRec, listReq)
	require.Equal(t, http.StatusOK, listRec.Code)

	var listEnv struct {
		Data []domain.BackupSnapshot `json:"data"`
	}
	require.NoError(t, json.Unmarshal(listRec.Body.Bytes(), &listEnv))
	require.Len(t, listEnv.Data, 1)
	assert.Equal(t, snapID, listEnv.Data[0].ID.String())

	// 6. GET /api/v1/backups/download/{id} -> 200 OK with X-Backup-SHA256 & exact bytes
	dlReq := httptest.NewRequest(http.MethodGet, "/api/v1/backups/download/"+snapID, nil)
	dlReq.Header.Set("Authorization", "Bearer "+token)
	dlRec := httptest.NewRecorder()
	router.ServeHTTP(dlRec, dlReq)
	require.Equal(t, http.StatusOK, dlRec.Code)
	assert.Equal(t, "application/octet-stream", dlRec.Header().Get("Content-Type"))
	assert.Equal(t, hex.EncodeToString(expectedSha[:]), dlRec.Header().Get("X-Backup-SHA256"))
	assert.Equal(t, validPayload, dlRec.Body.Bytes())

	// 7. DELETE /api/v1/backups/{id} -> 204 No Content, subsequent download -> 404
	delReq := httptest.NewRequest(http.MethodDelete, "/api/v1/backups/"+snapID, nil)
	delReq.Header.Set("Authorization", "Bearer "+token)
	delRec := httptest.NewRecorder()
	router.ServeHTTP(delRec, delReq)
	assert.Equal(t, http.StatusNoContent, delRec.Code)

	dlAgainRec := httptest.NewRecorder()
	router.ServeHTTP(dlAgainRec, dlReq)
	assert.Equal(t, http.StatusNotFound, dlAgainRec.Code)
}
