# SPDX-FileCopyrightText: Copyright © contributors to CloudNativePG, established as CloudNativePG a Series of LF Projects, LLC.
# SPDX-License-Identifier: Apache-2.0

ARG BASE=ghcr.io/cloudnative-pg/postgresql:18.7-minimal-trixie
FROM $BASE AS builder

ARG PG_MAJOR
ARG EXT_VERSION
# Release that clusters may already run: the CloudNativePG timescaledb-oss image
# that OpenEverest shipped before this one. See the README.
ARG UPGRADE_FROM_VERSION=2.30.1

USER 0

# Match the headers to the exact PostgreSQL package of the base image: PGDG
# republishes minors with new revisions, and the dev package depends on the
# client of the same revision.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      build-essential \
      cmake \
      libssl-dev \
      "postgresql-server-dev-${PG_MAJOR}=$(dpkg-query -W -f='${Version}' "postgresql-client-${PG_MAJOR}")"

ADD --checksum=sha256:c49c9615b2b6623f1c3ad2813b850d4c577d6c65c43bb8eee4b255e1e1af4a9f \
    https://github.com/timescale/timescaledb/archive/refs/tags/${EXT_VERSION}.tar.gz /tmp/timescaledb.tar.gz

RUN mkdir -p /src && \
    tar -xzf /tmp/timescaledb.tar.gz --strip-components=1 -C /src && \
    cmake -S /src -B /build \
      -DAPACHE_ONLY=ON \
      -DREGRESS_CHECKS=OFF \
      -DSEND_TELEMETRY_DEFAULT=OFF \
      -DPG_CONFIG="/usr/lib/postgresql/${PG_MAJOR}/bin/pg_config" && \
    cmake --build /build --parallel 2 && \
    DESTDIR=/out cmake --install /build && \
    test -f "/out/usr/share/postgresql/${PG_MAJOR}/extension/timescaledb--${UPGRADE_FROM_VERSION}--${EXT_VERSION}.sql"

# The loader loads the library of the version installed in the database, so
# ship UPGRADE_FROM_VERSION's library too, built against the same headers.
ADD --checksum=sha256:4b7af2be944280cc6be397b76fad3d6588ac93e771fdb19a485b358b21a50326 \
    https://github.com/timescale/timescaledb/archive/refs/tags/${UPGRADE_FROM_VERSION}.tar.gz /tmp/timescaledb-upgrade-from.tar.gz

RUN mkdir -p /src-upgrade-from && \
    tar -xzf /tmp/timescaledb-upgrade-from.tar.gz --strip-components=1 -C /src-upgrade-from && \
    cmake -S /src-upgrade-from -B /build-upgrade-from \
      -DAPACHE_ONLY=ON \
      -DREGRESS_CHECKS=OFF \
      -DSEND_TELEMETRY_DEFAULT=OFF \
      -DPG_CONFIG="/usr/lib/postgresql/${PG_MAJOR}/bin/pg_config" && \
    cmake --build /build-upgrade-from --parallel 2 && \
    DESTDIR=/out-upgrade-from cmake --install /build-upgrade-from && \
    cp "/out-upgrade-from/usr/lib/postgresql/${PG_MAJOR}/lib/timescaledb-${UPGRADE_FROM_VERSION}.so" \
      "/out/usr/lib/postgresql/${PG_MAJOR}/lib/"

FROM scratch
ARG PG_MAJOR

COPY --from=builder /src/LICENSE /licenses/timescaledb/
COPY --from=builder /out/usr/lib/postgresql/${PG_MAJOR}/lib/timescaledb* /lib/
COPY --from=builder /out/usr/share/postgresql/${PG_MAJOR}/extension/timescaledb* /share/extension/

USER 65532:65532
