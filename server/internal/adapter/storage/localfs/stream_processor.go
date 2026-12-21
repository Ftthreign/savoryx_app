package localfs

import (
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"io"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
)

const streamCopyBufferSize = 32 * 1024 // 32 KB fixed O(1) copy buffer

// ProcessAndWrite validates the first 9 header bytes (SVRXBK01 + mandatory 0x01
// encryption flag) and streams the payload to dst while computing SHA-256 in a
// single pass with O(1) memory overhead and a strict maxBytes cap (default 10 MB).
func ProcessAndWrite(
	r io.Reader,
	dst io.Writer,
	maxBytes int64,
) (int64, string, error) {
	if r == nil {
		return 0, "", fmt.Errorf("%w: input stream is nil", domain.ErrInvalidInput)
	}
	if dst == nil {
		return 0, "", fmt.Errorf("%w: destination writer is nil", domain.ErrInvalidInput)
	}
	if maxBytes <= 0 {
		maxBytes = domain.MaxBackupSizeBytes
	}

	// 1. Inspect the first 9 bytes before touching dst (zero disk I/O on bad headers).
	headerPrefix := make([]byte, domain.BackupHeaderPrefixLength)
	if _, err := io.ReadFull(r, headerPrefix); err != nil {
		if errors.Is(err, io.EOF) || errors.Is(err, io.ErrUnexpectedEOF) {
			return 0, "", fmt.Errorf("%w: stream shorter than 9-byte header prefix", domain.ErrInvalidMagicHeader)
		}
		return 0, "", fmt.Errorf("failed to read backup header prefix: %w", err)
	}

	if err := domain.ValidateCloudBackupHeaderPrefix(headerPrefix); err != nil {
		return 0, "", err
	}

	// 2. Single-pass TeeReader + SHA-256 with maxBytes+1 limit to detect overflow in O(1) RAM.
	hasher := sha256.New()
	combined := io.MultiReader(bytes.NewReader(headerPrefix), r)
	limited := io.LimitReader(combined, maxBytes+1)
	tee := io.TeeReader(limited, hasher)

	buf := make([]byte, streamCopyBufferSize)
	written, err := io.CopyBuffer(dst, tee, buf)
	if err != nil {
		return written, "", fmt.Errorf("failed to stream backup payload: %w", err)
	}

	if written > maxBytes {
		return written, "", fmt.Errorf("%w: payload exceeded %d bytes", domain.ErrBackupTooLarge, maxBytes)
	}
	if written < domain.MinBackupSizeBytes {
		return written, "", fmt.Errorf("%w: payload shorter than minimum %d bytes", domain.ErrInvalidMagicHeader, domain.MinBackupSizeBytes)
	}

	return written, hex.EncodeToString(hasher.Sum(nil)), nil
}
