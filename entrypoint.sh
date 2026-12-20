#!/bin/sh
set -eu

: "${UUID:?Set UUID to a random UUID (keep it secret)}"
PORT="${PORT:-3000}"
WS_PATH="${WS_PATH:-/ws}"

case "$UUID" in
  [0-9a-fA-F]*-[0-9a-fA-F]*-[0-9a-fA-F]*-[0-9a-fA-F]*-[0-9a-fA-F]*) ;;
  *) echo "UUID does not look like a UUID" >&2; exit 1 ;;
esac

case "$PORT" in
  ''|*[!0-9]*) echo "PORT must be a number" >&2; exit 1 ;;
esac

case "$WS_PATH" in
  /*) ;;
  *) echo "WS_PATH must start with /" >&2; exit 1 ;;
esac

# Reject characters that would break out of the JSON strings below.
case "$WS_PATH" in
  *'"'*|*'\'*|*' '*)
    echo "WS_PATH contains unsupported characters" >&2; exit 1 ;;
esac

cat > /tmp/config.json <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "tag": "vless-ws",
      "listen": "0.0.0.0",
      "port": ${PORT},
      "protocol": "vless",
      "settings": {
        "clients": [{ "id": "${UUID}", "email": "personal" }],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "security": "none",
        "wsSettings": { "path": "${WS_PATH}" }
      },
      "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls", "quic"],
        "routeOnly": true
      }
    }
  ],
  "outbounds": [
    { "tag": "direct", "protocol": "freedom" },
    { "tag": "block", "protocol": "blackhole" }
  ],
  "routing": {
    "domainStrategy": "AsIs",
    "rules": [
      { "type": "field", "ip": ["geoip:private"], "outboundTag": "block" },
      { "type": "field", "protocol": ["bittorrent"], "outboundTag": "block" }
    ]
  }
}
EOF

xray run -test -c /tmp/config.json
echo "starting VLESS+WebSocket on 0.0.0.0:${PORT} path ${WS_PATH} (TLS terminated by the platform hostname; client port is 443)"
exec xray run -c /tmp/config.json
