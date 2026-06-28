# api-gateway

Envoy v3 edge gateway for the zaentrum platform. Terminates TLS,
validates Keycloak-issued JWTs, fans out to the per-domain backend
services, and sidecars `oauth2-proxy` for any cookie-session routes that
aren't pure-API.

## Status

**Scaffold; mostly declarative config.**

The only Go in here is a tiny `cmd/healthz` HTTP server that backs the
readiness probe so it doesn't depend on the full JWT stack being
functional. The Envoy and oauth2-proxy configs are starting points that
show the intended shape and are templated per environment at deploy time.

## Layout

```
manifests/
  envoy-config.yaml            # Envoy v3 bootstrap, jwt_authn filter wired to Keycloak
  oauth2-proxy-config.yaml     # oauth2-proxy config (OIDC provider = Keycloak)
k8s/
  deployment.yaml              # 2 replicas; envoy + oauth2-proxy + healthz sidecars
  service.yaml                 # ClusterIP
  route.yaml                   # OpenShift Route -> the edge host
cmd/healthz/main.go            # /healthz on :8080 returning {"status":"ok"}
go.mod
Dockerfile                     # distroless build of cmd/healthz
```

## Local development

```bash
go run ./cmd/healthz
curl -fsS http://localhost:8080/healthz
```

To smoke-test the Envoy config locally (requires `func-e` or a local
Envoy binary):

```bash
envoy -c manifests/envoy-config.yaml
```

## Build the container

```bash
docker build -t zaentrum/api-gateway .
```

The edge proxy itself runs the upstream `envoyproxy/envoy` image; this
container only ships the `cmd/healthz` sidecar. Build and push the image
to your own registry and update the image references in `k8s/` for your
environment.

## License

[MPL-2.0](LICENSE).
