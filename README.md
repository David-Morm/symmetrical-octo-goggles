# Personal VLESS over WebSocket

A single-user, authenticated VLESS + WebSocket endpoint using the official
Xray-core release, pinned by version and SHA-256 in the `Dockerfile`.
TLS is terminated by the platform hostname in front of the container;
inside the container Xray listens on plain HTTP/WebSocket.

This is not an open or public proxy: one UUID, supplied only through a
secret environment variable, and private-address plus BitTorrent traffic
is blocked in the routing rules.

## Deploy (Maxlayer)

- Build type: `dockerfile`
- App port: `3000`
- Environment variables:
  - `UUID` — a random UUID, marked **secret** (required)
  - `WS_PATH` — WebSocket path, e.g. `/ws` (optional, default `/ws`)
  - `PORT` — optional, default `3000`; must match the app port setting

Generate a UUID locally, for example with `uuidgen`, and never commit it.

## Client

Replace the placeholders with your UUID, app hostname and path:

```text
vless://<UUID>@<app-hostname>:443?type=ws&security=tls&encryption=none&host=<app-hostname>&sni=<app-hostname>&path=%2Fws#personal
```

If `WS_PATH` is not `/ws`, URL-encode it in the `path` parameter.
