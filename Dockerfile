FROM alpine:3.22

ARG XRAY_VERSION=v26.11.9
ARG XRAY_SHA256=b651f7e1d9966ee2c1b1ee1bf8b52c72771824d3065dce96bbc8bcc19ed95f82

RUN apk add --no-cache ca-certificates curl unzip \
 && curl -fsSL -o /tmp/xray.zip \
      "https://github.com/XTLS/Xray-core/releases/download/${XRAY_VERSION}/Xray-linux-64.zip" \
 && echo "${XRAY_SHA256}  /tmp/xray.zip" | sha256sum -c - \
 && mkdir -p /usr/local/share/xray \
 && unzip -q /tmp/xray.zip xray geoip.dat geosite.dat -d /tmp/xray \
 && install -m 0755 /tmp/xray/xray /usr/local/bin/xray \
 && install -m 0644 /tmp/xray/geoip.dat /tmp/xray/geosite.dat /usr/local/share/xray/ \
 && rm -rf /tmp/xray /tmp/xray.zip \
 && addgroup -S app && adduser -S -G app app

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh

ENV PORT=3000 \
    WS_PATH=/ws \
    XRAY_LOCATION_ASSET=/usr/local/share/xray

USER app
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD nc -z 127.0.0.1 "${PORT:-3000}" || exit 1
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
