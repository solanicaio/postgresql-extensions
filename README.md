# postgresql-extensions
PostgreSQL extensions collection that can be used in Kubernetes with ImageVolumes

Images follow the [CloudNativePG image volume extension](https://cloudnative-pg.io/docs/current/imagevolume_extensions/)
layout and are built with the same tooling as
[cloudnative-pg/postgres-extensions-containers](https://github.com/cloudnative-pg/postgres-extensions-containers)
(see [BUILD.md](BUILD.md)), so extensions can be proposed upstream unchanged.

Images are published to `ghcr.io/solanicaio/<extension>:<version>-<pg version>-<distro>`.
ABI-sensitive extensions can use a PostgreSQL minor release in place of the
major so multiple compatible builds coexist.

| Extension | Image | Docs |
|-----------|-------|------|
| [Apache AGE](https://age.apache.org/) | `ghcr.io/solanicaio/age` | [age/README.md](age/README.md) |
| [pg_cron](https://github.com/citusdata/pg_cron) | `ghcr.io/solanicaio/pg-cron` | [pg-cron/README.md](pg-cron/README.md) |
| [pg_duckdb](https://github.com/duckdb/pg_duckdb) | `ghcr.io/solanicaio/pg-duckdb` | [pg-duckdb/README.md](pg-duckdb/README.md) |
| [pg_partman](https://github.com/pgpartman/pg_partman) | `ghcr.io/solanicaio/pg-partman` | [pg-partman/README.md](pg-partman/README.md) |
| [pg_pinecone](https://github.com/pinecone-io/pg_pinecone) | `ghcr.io/solanicaio/pg-pinecone` | [pg-pinecone/README.md](pg-pinecone/README.md) |
| [pg_repack](https://github.com/reorg/pg_repack) | `ghcr.io/solanicaio/pg-repack` | [pg-repack/README.md](pg-repack/README.md) |
| [TimescaleDB Apache-2.0](https://github.com/timescale/timescaledb) | `ghcr.io/solanicaio/timescaledb-oss` | [timescaledb-oss/README.md](timescaledb-oss/README.md) |
| [TimescaleDB Community](https://github.com/timescale/timescaledb) ¹ | `ghcr.io/solanicaio/timescaledb` | [timescaledb/README.md](timescaledb/README.md) |

¹ Includes components under the
[Timescale License](https://github.com/timescale/timescaledb/blob/main/tsl/LICENSE-TIMESCALE),
which is not open source and prohibits offering TimescaleDB to third parties
as a database service. Use it only for internal use or if you hold a license
from Timescale.
