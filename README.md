# Personal VLESS over WebSocket

A single-user, authenticated VLESS + WebSocket endpoint using the official
Xray-core release, pinned by version and SHA-256 in the `Dockerfile`.
TLS is terminated by the platform hostname in front of the container;
inside the container Xray listens on plain HTTP/WebSocket.

This is not an open or public proxy: one UUID, supplied only through a
secret environment variable, and private-address plus BitTorrent traffic
is blocked in the routing rules.

## Deploy (Maxlayer)

Either build type works:

- `dockerfile` (preferred): Xray is baked into the image at build time.
- `railpack` (default/automatic): `railpack.json` forces the shell
  provider and `start.sh` downloads the same pinned, SHA-256-verified
  Xray release at container start.

- App port: `3000` (internal container port; clients connect to the
  app hostname on `443`, never to `3000` directly)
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

## Troubleshooting

- `502 Bad Gateway` from the app hostname: the container is not running
  or not listening on the configured app port. Check the deployment log
  first (build failure vs. crash loop), then that the app port is `3000`
  and the secret `UUID` variable is set — without it the entrypoint
  exits immediately by design.
- A plain browser visit to `/` returning `404` is normal: Xray only
  answers WebSocket upgrades on `WS_PATH`.

Deploy note: if the platform shows no deployment after creation, a push to main triggers deploy-on-push.
