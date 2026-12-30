# `TimescaleDB` (Apache-2.0 Edition)

This image contains TimescaleDB 2.32.3 built with `APACHE_ONLY=ON`. It contains
the Apache-2.0 implementation and excludes Timescale License components.

The image is built separately against PostgreSQL 18.6 and 18.7:

| PostgreSQL | Trixie | Bookworm |
|---|---|---|
| 18.6 | `ghcr.io/solanicaio/timescaledb-oss:2.32.3-18.6-trixie` | `ghcr.io/solanicaio/timescaledb-oss:2.32.3-18.6-bookworm` |
| 18.7 | `ghcr.io/solanicaio/timescaledb-oss:2.32.3-18.7-trixie` | `ghcr.io/solanicaio/timescaledb-oss:2.32.3-18.7-bookworm` |

Building against each exact PostgreSQL minor is intentional. PostgreSQL 18.7
introduced an extension ABI/background-worker compatibility change, so the
provider must select the matching image by version range.

## Usage

```yaml
spec:
  imageName: ghcr.io/cloudnative-pg/postgresql:18.7-minimal-trixie
  postgresql:
    shared_preload_libraries:
      - timescaledb
    parameters:
      timescaledb.telemetry_level: "off"
      max_locks_per_transaction: "128"
    extensions:
      - name: timescaledb-oss
        image:
          reference: ghcr.io/solanicaio/timescaledb-oss:2.32.3-18.7-trixie
```

Create the extension in a `Database` resource with SQL version `2.32.3`.

## Updating an existing database

The TimescaleDB loader loads the library of the version installed in the
database (`timescaledb-<version>.so`). Besides this release, the image ships
the libraries of `UPGRADE_FROM_VERSIONS`, built against the same PostgreSQL
minor: 2.30.1 (the CloudNativePG `timescaledb-oss` image OpenEverest used
before) and 2.32.1 (the previous release of this image). A cluster switched to
this image keeps running the installed version until the extension is updated.

TimescaleDB only accepts `ALTER EXTENSION timescaledb UPDATE` as the first
statement of a session, so the `Database` resource's declarative update fails
with `cannot be updated after the old version has already been loaded`
([cloudnative-pg/cloudnative-pg#11987](https://github.com/cloudnative-pg/cloudnative-pg/issues/11987)).
Until that is fixed, update it from a new `psql -X` session in every database
that has the extension:

```sh
kubectl exec -n <namespace> <primary-pod> -c postgres -- \
  psql -X -d app -c "ALTER EXTENSION timescaledb UPDATE"
```
