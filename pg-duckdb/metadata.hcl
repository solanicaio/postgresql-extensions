# SPDX-FileCopyrightText: Copyright © contributors to CloudNativePG, established as CloudNativePG a Series of LF Projects, LLC.
# SPDX-License-Identifier: Apache-2.0
metadata = {
  name                     = "pg-duckdb"
  sql_name                 = "pg_duckdb"
  image_name               = "pg-duckdb"
  # pg_duckdb and DuckDB are MIT; openssl (Apache-2.0), curl and lz4 are
  # linked in.
  licenses                 = ["MIT", "Apache-2.0", "curl", "Zlib", "BSD-2-Clause"]
  # pg_duckdb hooks into the planner and executor.
  shared_preload_libraries = ["pg_duckdb"]
  postgresql_parameters    = {
    # Only superusers and members of this role can run DuckDB queries.
    "duckdb.postgres_role" = "app"
    # Per connection; the default (4GB) exceeds small test nodes.
    "duckdb.max_memory"    = "1024"
  }
  extension_control_path   = []
  dynamic_library_path     = []
  ld_library_path          = []
  bin_path                 = []
  env                      = {}
  auto_update_os_libs      = false
  required_extensions      = []
  create_extension         = true

  # Built from source against the headers of each PostgreSQL minor: minor
  # releases can break the extension ABI (18.7 did).
  versions = {
    trixie = {
      "18.7" = {
        pg_major   = "18"
        pg_version = "18.7"
        package    = "1.2.2"
        sql        = "1.2.2"
      }
    }
    bookworm = {
      "18.7" = {
        pg_major   = "18"
        pg_version = "18.7"
        package    = "1.2.2"
        sql        = "1.2.2"
      }
    }
  }
}
