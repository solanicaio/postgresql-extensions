# pg_duckdb
<!--
SPDX-FileCopyrightText: Copyright © contributors to CloudNativePG, established as CloudNativePG a Series of LF Projects, LLC.
SPDX-License-Identifier: Apache-2.0
-->

[pg_duckdb](https://github.com/duckdb/pg_duckdb) embeds the
[DuckDB](https://duckdb.org) analytical engine in PostgreSQL: it runs
analytical queries over PostgreSQL tables in DuckDB's vectorized, columnar
executor, and reads and writes Parquet, CSV, JSON, Iceberg and Delta files on
HTTP(S) and S3-compatible object storage.

The image is built from source with DuckDB, its `httpfs` extension and the
openssl, curl and lz4 libraries it needs linked into `pg_duckdb.so`, like
upstream's release builds, so no system libraries or downloads are needed to
query object storage. It is built for PostgreSQL 18.7 (images are tagged with
the minor, e.g. `1.2.2-18.7-trixie`), since minor releases can break the
extension ABI.

## Usage

### 1. Add the pg_duckdb extension image to your Cluster

Define the `pg-duckdb` extension under the `postgresql.extensions` section of
your `Cluster` resource. pg_duckdb must be loaded via
`shared_preload_libraries`.

Only superusers can run queries in DuckDB unless `duckdb.postgres_role` names
a role whose members can; it can only be set at server start. The example
grants it to the application owner, `app`.

`duckdb.max_memory` caps the memory DuckDB uses per connection (default
4096 MB); keep it well below the container's memory limit.

```yaml
apiVersion: postgresql.cnpg.io/v1
kind: Cluster
metadata:
  name: cluster-pg-duckdb
spec:
  imageName: ghcr.io/cloudnative-pg/postgresql:18.7-minimal-trixie
  instances: 1

  storage:
    size: 1Gi

  postgresql:
    shared_preload_libraries:
      - "pg_duckdb"
    parameters:
      duckdb.postgres_role: app
      duckdb.max_memory: "1024"
    extensions:
    - name: pg-duckdb
      image:
        reference: ghcr.io/solanicaio/pg-duckdb:1.2.2-18.7-trixie
```

### 2. Enable the extension in a database

Create the extension by creating or updating a `Database` resource. For
example, for the `app` database:

```yaml
apiVersion: postgresql.cnpg.io/v1
kind: Database
metadata:
  name: cluster-pg-duckdb-app
spec:
  name: app
  owner: app
  cluster:
    name: cluster-pg-duckdb
  extensions:
  - name: pg_duckdb
    version: '1.2.2'
```

### 3. Verify installation

Once the database is ready, connect to it with `psql` as the `app` user:

```sql
CREATE TABLE t AS SELECT g AS id FROM generate_series(1, 1000000) g;
SET duckdb.force_execution = true;
EXPLAIN SELECT count(*), sum(id) FROM t;  -- Custom Scan (DuckDBScan)
SELECT count(*), sum(id) FROM t;

-- Columnar DuckDB tables (temporary tables only, without MotherDuck)
CREATE TEMP TABLE events (id int, v text) USING duckdb;

-- Query DuckDB directly
SELECT * FROM duckdb.query('SELECT version()');
```

Reading local files needs the `pg_read_server_files` role, writing them
`pg_write_server_files`. Remote files (`https://`, `s3://`, …) need
credentials set up with `duckdb.create_simple_secret()`; see the
[upstream documentation](https://github.com/duckdb/pg_duckdb/tree/main/docs).

DuckDB keeps its extensions and spill files under `pg_duckdb/` in the data
directory (`duckdb.extension_directory`, `duckdb.temporary_directory`).
Extensions other than the built-in `httpfs`, `json`, `icu` and `parquet` are
downloaded from `extensions.duckdb.org` when a query first needs them; set
`duckdb.autoinstall_known_extensions` to `off` to prevent that.

## Licenses and Copyright

This container image contains software that may be licensed under various
open-source licenses.

All relevant license and copyright information for the `pg_duckdb` extension
and its dependencies are bundled within the image at:

```text
/licenses/
```

By using this image, you agree to comply with the terms of the licenses
contained therein.
