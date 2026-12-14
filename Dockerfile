# syntax=docker/dockerfile:1.7

# ---------------------------------------------------------------------------
# PostgreSQL 18 (server + client + contrib extensions) compiled from official
# source on Debian 13 (trixie-slim) with OpenSSL, ICU, LZ4, Zstd, XML/XSLT,
# and e2fs UUID support.
#
# Drop-in compatible with official postgres:18: supports POSTGRES_PASSWORD /
# POSTGRES_PASSWORD_FILE, POSTGRES_USER, POSTGRES_DB, POSTGRES_INITDB_ARGS,
# /docker-entrypoint-initdb.d, scram-sha-256 default auth, and rootless
# read-only execution as USER postgres (999:999).
# ---------------------------------------------------------------------------

ARG DEBIAN_BASE=debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0

ARG PG_VERSION=18.7
ARG PG_SHA256=441dfae4280cae3e0425e5f876f80559fb0731c140f1aae22b3e5a54d0411bfd

ARG PG_UID=999
ARG PG_GID=999

ARG IMAGE_CREATED=""
ARG IMAGE_REVISION=""
ARG IMAGE_SOURCE="https://github.com/dgcosenza/postgresql-docker"

# ---- Stage 1: compile PostgreSQL 18 + contrib from official source ---------
FROM ${DEBIAN_BASE} AS builder

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG PG_VERSION
ARG PG_SHA256

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get -y --no-install-recommends upgrade \
    && apt-get install -y --no-install-recommends \
        bison \
        build-essential \
        bzip2 \
        ca-certificates \
        curl \
        flex \
        libicu-dev \
        liblz4-dev \
        libreadline-dev \
        libssl-dev \
        libxml2-dev \
        libxslt1-dev \
        libzstd-dev \
        pkg-config \
        uuid-dev \
        zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /usr/src/postgresql

RUN set -eux; \
    curl -fsSL --retry 3 "https://ftp.postgresql.org/pub/source/v${PG_VERSION}/postgresql-${PG_VERSION}.tar.bz2" -o /tmp/postgresql.tar.bz2; \
    printf '%s  /tmp/postgresql.tar.bz2\n' "${PG_SHA256}" | sha256sum -c -; \
    tar -xjf /tmp/postgresql.tar.bz2 -C /usr/src/postgresql --strip-components=1; \
    rm -f /tmp/postgresql.tar.bz2; \
    sed -ri 's!^#define DEFAULT_PGSOCKET_DIR .*!#define DEFAULT_PGSOCKET_DIR "/var/run/postgresql"!' src/include/pg_config_manual.h; \
    ./configure \
        --prefix=/usr/local \
        --with-openssl \
        --with-icu \
        --with-lz4 \
        --with-zstd \
        --with-libxml \
        --with-libxslt \
        --with-uuid=e2fs \
        --with-readline \
        --with-zlib \
        --disable-rpath; \
    make -j"$(nproc)" world-bin; \
    make install-world-bin DESTDIR=/staging; \
    rm -rf \
        /staging/usr/local/include \
        /staging/usr/local/lib/pkgconfig \
        /staging/usr/local/lib/postgresql/pgxs \
        /staging/usr/local/lib/*.a; \
    find /staging/usr/local/bin /staging/usr/local/lib -type f \( -executable -o -name '*.so*' \) -exec strip --strip-unneeded '{}' + 2>/dev/null || true; \
    install -d /staging/usr/share/doc/postgresql-notices; \
    install -m 0644 COPYRIGHT /staging/usr/share/doc/postgresql-notices/COPYRIGHT

# ---- Stage 2: fully upgraded Debian 13 runtime OS layer --------------------
FROM ${DEBIAN_BASE} AS os-base

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG PG_UID
ARG PG_GID

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get -y --no-install-recommends upgrade; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        libicu76 \
        liblz4-1 \
        libreadline8t64 \
        libssl3t64 \
        libuuid1 \
        libxml2 \
        libxslt1.1 \
        libzstd1 \
        locales \
        tini \
        tzdata \
        zlib1g; \
    sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen; \
    locale-gen; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*; \
    groupadd --system --gid "${PG_GID}" postgres; \
    useradd --system --uid "${PG_UID}" --gid postgres \
        --home-dir /var/lib/postgresql --create-home --shell /usr/sbin/nologin postgres; \
    install -d -o postgres -g postgres -m 0700 /var/lib/postgresql/data; \
    install -d -o postgres -g postgres -m 2775 /var/run/postgresql; \
    install -d -o postgres -g postgres -m 0755 /docker-entrypoint-initdb.d

COPY --from=builder /staging/usr/local/ /usr/local/
COPY --from=builder /staging/usr/share/doc/postgresql-notices/ /usr/share/doc/postgresql-notices/
COPY --chmod=0755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN set -eux; \
    ldconfig; \
    if ldd /usr/local/bin/postgres /usr/local/bin/psql /usr/local/bin/initdb | grep 'not found'; then exit 1; fi; \
    postgres --version; \
    psql --version

# ---- Stage 3: clean multi-arch runtime image (zero base-upgrade waste) -----
FROM scratch

ARG PG_VERSION
ARG IMAGE_CREATED
ARG IMAGE_REVISION
ARG IMAGE_SOURCE

# hadolint ignore=DL3067
COPY --from=os-base / /

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    DEBIAN_FRONTEND=noninteractive \
    LANG=en_US.utf8 \
    PGDATA=/var/lib/postgresql/data \
    PG_VERSION=${PG_VERSION}

LABEL org.opencontainers.image.title="PostgreSQL 18 (Debian 13)" \
      org.opencontainers.image.description="Hardened, multi-arch Debian 13 (trixie-slim) build of PostgreSQL 18 from official source with OpenSSL, ICU, LZ4, Zstd, and contrib extensions." \
      org.opencontainers.image.url="https://hub.docker.com/r/dgcosenza/postgresql" \
      org.opencontainers.image.source="${IMAGE_SOURCE}" \
      org.opencontainers.image.documentation="${IMAGE_SOURCE}#readme" \
      org.opencontainers.image.version="${PG_VERSION}" \
      org.opencontainers.image.revision="${IMAGE_REVISION}" \
      org.opencontainers.image.created="${IMAGE_CREATED}" \
      org.opencontainers.image.licenses="PostgreSQL AND MIT" \
      org.opencontainers.image.vendor="Daniel G. Cosenza from FNX Labs" \
      org.opencontainers.image.authors="Daniel G. Cosenza from FNX Labs" \
      org.opencontainers.image.base.name="debian:trixie-slim" \
      io.github.dgcosenza.postgresql.upstream_version="${PG_VERSION}"

VOLUME /var/lib/postgresql/data
WORKDIR /var/lib/postgresql

USER postgres
EXPOSE 5432
STOPSIGNAL SIGINT

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD ["sh", "-c", "pg_isready -U \"${POSTGRES_USER:-postgres}\" -d \"${POSTGRES_DB:-${POSTGRES_USER:-postgres}}\" -h 127.0.0.1 -p 5432"]

ENTRYPOINT ["/usr/bin/tini", "--", "docker-entrypoint.sh"]
CMD ["postgres"]
