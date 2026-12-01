# SPDX-FileCopyrightText: Copyright © contributors to CloudNativePG, established as CloudNativePG a Series of LF Projects, LLC.
# SPDX-License-Identifier: Apache-2.0

ARG BASE=ghcr.io/cloudnative-pg/postgresql:18.7-minimal-trixie
FROM $BASE AS builder

ARG PG_MAJOR
ARG EXT_VERSION
ARG TARGETARCH
ARG RUST_VERSION=1.100.1
ARG PGRX_VERSION=0.19.2

USER 0

# pg_pinecone is a Rust (pgrx) extension without Debian packages, and the
# upstream release tarballs need a newer glibc than bookworm ships: build it
# against the headers of the PostgreSQL minor this image targets. The dev
# package is pinned to the base image's own PostgreSQL package: PGDG
# republishes minors with new revisions, and the dev package depends on the
# client of the same revision.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      build-essential \
      ca-certificates \
      clang \
      curl \
      libclang-dev \
      pkg-config \
      "postgresql-server-dev-${PG_MAJOR}=$(dpkg-query -W -f='${Version}' "postgresql-client-${PG_MAJOR}")"

ENV RUSTUP_HOME=/opt/rustup CARGO_HOME=/opt/cargo PATH=/opt/cargo/bin:${PATH}
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | \
      sh -s -- -y --profile minimal --default-toolchain "${RUST_VERSION}" && \
    cargo install cargo-pgrx --version "${PGRX_VERSION}" --locked

ADD --checksum=sha256:6c90135febcaeb8bfc9a2d2627d909cff97625ca8c7951f5f306795b432b8f5c \
    https://github.com/pinecone-io/pg_pinecone/archive/refs/tags/v${EXT_VERSION}.tar.gz /tmp/pg_pinecone.tar.gz

# x86-64-v3 (AVX2, POPCNT) matches the upstream release artifacts: the generic
# x86-64 baseline makes the native engine's code scan about 2.6x slower. The
# arm64 baseline already has the instructions it needs.
RUN mkdir -p /src && \
    tar -xzf /tmp/pg_pinecone.tar.gz --strip-components=1 -C /src && \
    cd /src/pg_pinecone && \
    pg_config="/usr/lib/postgresql/${PG_MAJOR}/bin/pg_config" && \
    cargo pgrx init "--pg${PG_MAJOR}" "${pg_config}" && \
    if [ "${TARGETARCH}" = amd64 ]; then export RUSTFLAGS="-C target-cpu=x86-64-v3"; fi && \
    cargo --locked pgrx package --pg-config "${pg_config}" --out-dir /out && \
    test -f "/out/usr/share/postgresql/${PG_MAJOR}/extension/pg_pinecone--${EXT_VERSION}.sql"

FROM scratch
ARG PG_MAJOR

# Licenses
COPY --from=builder /src/LICENSE /licenses/pg_pinecone/

# Libraries
COPY --from=builder /out/usr/lib/postgresql/${PG_MAJOR}/lib/pg_pinecone.so /lib/

# Share
COPY --from=builder /out/usr/share/postgresql/${PG_MAJOR}/extension/pg_pinecone* /share/extension/

USER 65532:65532
