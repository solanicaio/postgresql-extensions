# SPDX-FileCopyrightText: Copyright © contributors to CloudNativePG, established as CloudNativePG a Series of LF Projects, LLC.
# SPDX-License-Identifier: Apache-2.0
metadata = {
  name                     = "pgvector"
  sql_name                 = "vector"
  image_name               = "pgvector"
  licenses                 = ["PostgreSQL"]
  shared_preload_libraries = []
  postgresql_parameters    = {}
  extension_control_path   = []
  dynamic_library_path     = []
  ld_library_path          = []
  bin_path                 = []
  env                      = {}
  auto_update_os_libs      = false
  required_extensions      = []
  create_extension         = true

  versions = {
    trixie = {
      "18" = {
        // renovate: suite=trixie-pgdg depName=postgresql-18-pgvector
        package = "0.8.7-2.pgdg13+1"
        // renovate: suite=trixie-pgdg depName=postgresql-18-pgvector extractVersion=^(?<version>\d+\.\d+\.\d+)
        sql     = "0.8.7"
      }
      "19" = {
        build = false # Enable when the CloudNativePG PostgreSQL 19 operand image ships.
        // renovate: suite=trixie-pgdg depName=postgresql-19-pgvector
        package = "0.8.7-2.pgdg13+1"
        // renovate: suite=trixie-pgdg depName=postgresql-19-pgvector extractVersion=^(?<version>\d+\.\d+\.\d+)
        sql     = "0.8.7"
      }
    }
    bookworm = {
      "18" = {
        // renovate: suite=bookworm-pgdg depName=postgresql-18-pgvector
        package = "0.8.7-2.pgdg12+1"
        // renovate: suite=bookworm-pgdg depName=postgresql-18-pgvector extractVersion=^(?<version>\d+\.\d+\.\d+)
        sql     = "0.8.7"
      }
      "19" = {
        build = false # Enable when the CloudNativePG PostgreSQL 19 operand image ships.
        // renovate: suite=bookworm-pgdg depName=postgresql-19-pgvector
        package = "0.8.7-2.pgdg12+1"
        // renovate: suite=bookworm-pgdg depName=postgresql-19-pgvector extractVersion=^(?<version>\d+\.\d+\.\d+)
        sql     = "0.8.7"
      }
    }
  }
}
