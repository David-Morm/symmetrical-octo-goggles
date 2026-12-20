#!/bin/sh
# Railpack / shell-provider entry point.
#
# The Dockerfile build already contains Xray, so this script is only used
# when the platform builds with Railpack (shell provider) instead of the
# Dockerfile. In that case Xray is downloaded once at container start,
# pinned by version and verified by SHA-256, exactly as in the Dockerfile.
set -eu

cd "$(dirname "$0")"

if command -v xray >/dev/null 2>&1; then
  exec sh ./entrypoint.sh
fi

XRAY_VERSION="v26.11.9"
XRAY_SHA256="b651f7e1d9966ee2c1b1ee1bf8b52c72771824d3065dce96bbc8bcc19ed95f82"
XRAY_DIR="${TMPDIR:-/tmp}/xray-bin"
mkdir -p "$XRAY_DIR"

if [ ! -x "$XRAY_DIR/xray" ]; then
  echo "xray not found; downloading Xray-core ${XRAY_VERSION} (pinned, SHA-256 verified)"
  ZIP="$XRAY_DIR/xray.zip"
  URL="https://github.com/XTLS/Xray-core/releases/download/${XRAY_VERSION}/Xray-linux-64.zip"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL -o "$ZIP" "$URL"
  elif command -v wget >/dev/null 2>&1; then
    wget -q -O "$ZIP" "$URL"
  else
    echo "error: need curl or wget to download Xray (deploy.aptPackages in railpack.json provides curl)" >&2
    exit 1
  fi

  echo "${XRAY_SHA256}  ${ZIP}" | sha256sum -c -

  if command -v unzip >/dev/null 2>&1; then
    unzip -qo "$ZIP" xray geoip.dat geosite.dat -d "$XRAY_DIR"
  elif command -v python3 >/dev/null 2>&1; then
    python3 - "$ZIP" "$XRAY_DIR" <<'PY'
import sys, zipfile
zip_path, dest = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(zip_path) as z:
    for name in ("xray", "geoip.dat", "geosite.dat"):
        z.extract(name, dest)
PY
  else
    echo "error: need unzip or python3 to extract Xray (deploy.aptPackages in railpack.json provides unzip)" >&2
    exit 1
  fi

  chmod +x "$XRAY_DIR/xray"
  rm -f "$ZIP"
fi

export PATH="$XRAY_DIR:$PATH"
export XRAY_LOCATION_ASSET="${XRAY_LOCATION_ASSET:-$XRAY_DIR}"
exec sh ./entrypoint.sh
