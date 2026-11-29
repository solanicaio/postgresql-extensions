# `pg_pinecone`

[pg_pinecone](https://github.com/pinecone-io/pg_pinecone) is an Apache-2.0
vector search extension from Pinecone. It adds a `pinecone` index access method
over pgvector columns, with filtered search on index key columns, and can
optionally sync a table to a Pinecone index.

This image contains pg_pinecone 0.13.0 built from source with pgrx. It is built
separately against PostgreSQL 18.6 and 18.7, because PostgreSQL 18.7 changed
the extension ABI for background workers:

| PostgreSQL | Trixie | Bookworm |
|---|---|---|
| 18.6 | `ghcr.io/solanicaio/pg-pinecone:0.13.0-18.6-trixie` | `ghcr.io/solanicaio/pg-pinecone:0.13.0-18.6-bookworm` |
| 18.7 | `ghcr.io/solanicaio/pg-pinecone:0.13.0-18.7-trixie` | `ghcr.io/solanicaio/pg-pinecone:0.13.0-18.7-bookworm` |

Upstream release binaries need glibc 2.39, so they don't load on Bookworm;
building from source covers both distributions. On `amd64` the image is built
for `x86-64-v3` (AVX2), as upstream recommends, so nodes need a CPU from about
2015 or later (Haswell / Zen).

pg_pinecone needs [pgvector](../pgvector/README.md). The standard CloudNativePG
operand images already contain it; the `minimal` and `system` images do not.

## Usage

```yaml
spec:
  imageName: ghcr.io/cloudnative-pg/postgresql:18.7-minimal-trixie
  postgresql:
    shared_preload_libraries:
      - pg_pinecone
    extensions:
      - name: pgvector
        image:
          reference: ghcr.io/solanicaio/pgvector:0.8.7-18-trixie
      - name: pg-pinecone
        image:
          reference: ghcr.io/solanicaio/pg-pinecone:0.13.0-18.7-trixie
```

Preloading is optional for local indexes. It starts the background worker
needed for automatic index maintenance and for syncing to Pinecone.

Create `vector` before `pg_pinecone` (list it first in the `Database`
resource), or run `SELECT pinecone._install_opclasses();` as a superuser after
both exist. pg_pinecone isn't a trusted extension, so a superuser creates it.

A table owner that isn't a superuser needs these grants to build a local index:

```sql
GRANT USAGE ON SCHEMA pinecone TO app;
GRANT SELECT, INSERT, UPDATE ON pinecone._am_engine TO app;
```

```sql
CREATE INDEX ON items USING pinecone (embedding vector_l2_ops, tenant_id)
  WITH (mode = 'local');
```

See the upstream [reference](https://github.com/pinecone-io/pg_pinecone/blob/main/docs/reference.md)
for the other grant bundles, index options and `pinecone.doctor()`.
