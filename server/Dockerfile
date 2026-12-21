FROM golang:1.26-alpine AS builder

WORKDIR /src

RUN apk add --no-cache ca-certificates tzdata

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build \
    -trimpath \
    -ldflags="-s -w" \
    -o /out/savoryx-api ./cmd/api

FROM gcr.io/distroless/static-debian12:nonroot AS runner

WORKDIR /

COPY --from=builder /usr/share/zoneinfo /usr/share/zoneinfo
COPY --from=builder /out/savoryx-api /savoryx-api

USER 65532:65532

EXPOSE 8080

ENTRYPOINT ["/savoryx-api"]
