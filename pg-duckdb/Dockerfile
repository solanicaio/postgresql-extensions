# SPDX-FileCopyrightText: Copyright © contributors to CloudNativePG, established as CloudNativePG a Series of LF Projects, LLC.
# SPDX-License-Identifier: Apache-2.0

ARG BASE=ghcr.io/cloudnative-pg/postgresql:18.7-minimal-trixie
FROM $BASE AS builder

ARG PG_MAJOR
ARG EXT_VERSION
# Commit of the v${EXT_VERSION} tag; it also pins the DuckDB submodule.
ARG EXT_COMMIT=4e921ffbe4a16b3caec6cf24ca0151fa9d88032d
# vcpkg release 2026.06.24, as upstream's release workflow uses.
ARG VCPKG_COMMIT=cd61e1e26a038e82d6550a3ebbe0fbbfe7da78e3

USER 0

# pg_duckdb has no Debian packages. Match the headers to the exact PostgreSQL
# package of the base image: PGDG republishes minors with new revisions, and
# the dev package depends on the client of the same revision.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      build-essential \
      ca-certificates \
      cmake \
      curl \
      git \
      libicu-dev \
      ninja-build \
      patchelf \
      perl \
      pkg-config \
      tar \
      unzip \
      zip \
      "postgresql-server-dev-${PG_MAJOR}=$(dpkg-query -W -f='${Version}' "postgresql-client-${PG_MAJOR}")"

RUN git clone --quiet --depth 1 --branch "v${EXT_VERSION}" \
      --recurse-submodules --shallow-submodules \
      https://github.com/duckdb/pg_duckdb.git /src && \
    test "$(git -C /src rev-parse HEAD)" = "${EXT_COMMIT}"

# Use the system cmake and ninja: vcpkg has no prebuilt tools for arm64.
# patchelf is installed too, or vcpkg downloads it from GitHub releases.
ENV VCPKG_FORCE_SYSTEM_BINARIES=1
RUN git clone --quiet https://github.com/microsoft/vcpkg.git /opt/vcpkg && \
    git -C /opt/vcpkg checkout --quiet "${VCPKG_COMMIT}" && \
    /opt/vcpkg/bootstrap-vcpkg.sh -disableMetrics

# ReleaseStatic, like upstream's release builds, links DuckDB, httpfs and the
# openssl, curl and lz4 it needs into pg_duckdb.so: the operand images ship
# no libcurl, and nothing has to be downloaded at runtime to read from
# HTTP(S) or S3. with_llvm=no skips the JIT bitcode, which would need clang.
# DESTDIR is only passed to install: vcpkg's CMake installs would honor it.
RUN cd /src && \
    args="DUCKDB_BUILD=ReleaseStatic with_llvm=no PG_CONFIG=/usr/lib/postgresql/${PG_MAJOR}/bin/pg_config VCPKG_TOOLCHAIN_PATH=/opt/vcpkg/scripts/buildsystems/vcpkg.cmake" && \
    make -j"$(nproc)" ${args} && \
    make install ${args} DESTDIR=/out && \
    so="/out/usr/lib/postgresql/${PG_MAJOR}/lib/pg_duckdb.so" && \
    ldd "${so}" && \
    if ldd "${so}" | grep -E 'not found|libduckdb|libssl|libcrypto|libcurl|liblz4'; then \
      echo "pg_duckdb.so has unexpected dynamic dependencies" >&2; exit 1; \
    fi && \
    grep -qx "default_version = '${EXT_VERSION}'" "/out/usr/share/postgresql/${PG_MAJOR}/extension/pg_duckdb.control" && \
    ls "/out/usr/share/postgresql/${PG_MAJOR}/extension/pg_duckdb--"*"${EXT_VERSION}.sql"

# Licenses of pg_duckdb, DuckDB and the libraries vcpkg built and linked in
# (openssl, curl, zlib), not of vcpkg's build-time helper ports.
RUN mkdir -p /licenses/pg_duckdb /licenses/duckdb && \
    cp /src/LICENSE /src/NOTICE /licenses/pg_duckdb/ && \
    cp /src/third_party/duckdb/LICENSE /licenses/duckdb/ && \
    for copyright in /src/third_party/duckdb/build/release/vcpkg_installed/*/share/*/copyright; do \
      port="$(basename "$(dirname "${copyright}")")" && \
      case "${port}" in vcpkg-*) continue ;; esac && \
      dir="/licenses/${port}" && \
      mkdir -p "${dir}" && cp "${copyright}" "${dir}/"; \
    done

FROM scratch
ARG PG_MAJOR

# Licenses
COPY --from=builder /licenses/ /licenses/

# Libraries
COPY --from=builder /out/usr/lib/postgresql/${PG_MAJOR}/lib/pg_duckdb.so /lib/

# Share
COPY --from=builder /out/usr/share/postgresql/${PG_MAJOR}/extension/pg_duckdb* /share/extension/

USER 65532:65532
