# Base-image registry prefix. Empty default = public Docker Hub; a private
# deploy mirror passes --build-arg BASE=registry.example/library/ .
ARG BASE=
# Multi-stage build of the healthz sidecar.
# The actual edge proxy is the envoyproxy/envoy upstream image, not this one.

FROM ${BASE}golang:1.23-alpine AS build
WORKDIR /src
COPY go.mod ./
COPY cmd ./cmd
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/healthz ./cmd/healthz

FROM ${BASE}distroless/static-debian12:nonroot
COPY --from=build /out/healthz /healthz
USER nonroot:nonroot
EXPOSE 8080
ENTRYPOINT ["/healthz"]
