# Debian base on purpose: the rathole release binary needs glibc and OpenSSL 3,
# which the Alpine base image does not provide.
FROM ghcr.io/home-assistant/base-debian:trixie

# Pinned rathole release (amd64). To update, change both values.
ARG RATHOLE_VERSION=v0.5.0
ARG RATHOLE_SHA256=3e7d0d0f365120cd3cd351d147d1a12ee960c8068b464d4dd533a3821873b80e

RUN set -eu; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl libssl3t64 unzip; \
    rm -rf /var/lib/apt/lists/*; \
    curl -fsSL -o /tmp/rathole.zip \
      "https://github.com/rathole-org/rathole/releases/download/${RATHOLE_VERSION}/rathole-x86_64-unknown-linux-gnu.zip"; \
    echo "${RATHOLE_SHA256}  /tmp/rathole.zip" | sha256sum -c -; \
    unzip /tmp/rathole.zip rathole -d /usr/local/bin; \
    chmod 755 /usr/local/bin/rathole; \
    rm /tmp/rathole.zip; \
    /usr/local/bin/rathole --version

COPY run.sh /
RUN chmod a+x /run.sh

CMD [ "/run.sh" ]
