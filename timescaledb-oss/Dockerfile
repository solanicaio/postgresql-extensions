# SPDX-FileCopyrightText: Copyright © contributors to CloudNativePG, established as CloudNativePG a Series of LF Projects, LLC.
# SPDX-License-Identifier: Apache-2.0

ARG BASE=ghcr.io/cloudnative-pg/postgresql:18.7-minimal-trixie
FROM $BASE AS builder

ARG PG_MAJOR
ARG EXT_VERSION
# Releases that clusters may already run. See the README. Each one needs an ADD
# with its checksum below.
ARG UPGRADE_FROM_VERSIONS="2.30.1 2.32.1"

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

ADD --checksum=sha256:9d76587f2968165ba5971dca5d622bb318dbea98daf765afb18787f82cbea1f5 \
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
    for v in ${UPGRADE_FROM_VERSIONS}; do \
      test -f "/out/usr/share/postgresql/${PG_MAJOR}/extension/timescaledb--${v}--${EXT_VERSION}.sql" || exit 1; \
    done

# The loader loads the library of the version installed in the database, so
# ship the libraries of UPGRADE_FROM_VERSIONS too, built against the same
# headers.
ADD --checksum=sha256:4b7af2be944280cc6be397b76fad3d6588ac93e771fdb19a485b358b21a50326 \
    https://github.com/timescale/timescaledb/archive/refs/tags/2.30.1.tar.gz /tmp/upgrade-from/
ADD --checksum=sha256:c49c9615b2b6623f1c3ad2813b850d4c577d6c65c43bb8eee4b255e1e1af4a9f \
    https://github.com/timescale/timescaledb/archive/refs/tags/2.32.1.tar.gz /tmp/upgrade-from/

RUN set -e; \
    for v in ${UPGRADE_FROM_VERSIONS}; do \
      mkdir -p "/src-${v}"; \
      tar -xzf "/tmp/upgrade-from/${v}.tar.gz" --strip-components=1 -C "/src-${v}"; \
      cmake -S "/src-${v}" -B "/build-${v}" \
        -DAPACHE_ONLY=ON \
        -DREGRESS_CHECKS=OFF \
        -DSEND_TELEMETRY_DEFAULT=OFF \
        -DPG_CONFIG="/usr/lib/postgresql/${PG_MAJOR}/bin/pg_config"; \
      cmake --build "/build-${v}" --parallel 2; \
      DESTDIR="/out-${v}" cmake --install "/build-${v}"; \
      cp "/out-${v}/usr/lib/postgresql/${PG_MAJOR}/lib/timescaledb-${v}.so" \
        "/out/usr/lib/postgresql/${PG_MAJOR}/lib/"; \
    done

FROM scratch
ARG PG_MAJOR

COPY --from=builder /src/LICENSE /licenses/timescaledb/
COPY --from=builder /out/usr/lib/postgresql/${PG_MAJOR}/lib/timescaledb* /lib/
COPY --from=builder /out/usr/share/postgresql/${PG_MAJOR}/extension/timescaledb* /share/extension/

USER 65532:65532
