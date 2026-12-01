# SPDX-FileCopyrightText: Copyright © contributors to CloudNativePG, established as CloudNativePG a Series of LF Projects, LLC.
# SPDX-License-Identifier: Apache-2.0
metadata = {
  name                     = "pg-pinecone"
  sql_name                 = "pg_pinecone"
  image_name               = "pg-pinecone"
  licenses                 = ["Apache-2.0"]
  # Optional for the native engine; starts the background worker that runs
  # automatic index maintenance and the remote engine's sync.
  shared_preload_libraries = ["pg_pinecone"]
  postgresql_parameters    = {}
  extension_control_path   = []
  dynamic_library_path     = []
  ld_library_path          = []
  bin_path                 = []
  env                      = {}
  auto_update_os_libs      = false
  # pg_pinecone indexes pgvector columns: it relies on the pgvector that
  # the standard CloudNativePG operand images ship.
  required_extensions      = []
  create_extension         = true

  # Built from source against each PostgreSQL minor's headers: minor releases
  # can break the extension ABI (18.7 did).
  versions = {
    trixie = {
      "18.6" = {
        pg_major      = "18"
        pg_version    = "18.6"
        pg_server_dev = "18.6-1.pgdg13+2"
        package       = "0.13.0"
        sql           = "0.13.0"
      }
      "18.7" = {
        pg_major      = "18"
        pg_version    = "18.7"
        pg_server_dev = "18.7-1.pgdg13+5"
        package       = "0.13.0"
        sql           = "0.13.0"
      }
    }
    bookworm = {
      "18.6" = {
        pg_major      = "18"
        pg_version    = "18.6"
        pg_server_dev = "18.6-1.pgdg12+2"
        package       = "0.13.0"
        sql           = "0.13.0"
      }
      "18.7" = {
        pg_major      = "18"
        pg_version    = "18.7"
        pg_server_dev = "18.7-1.pgdg12+5"
        package       = "0.13.0"
        sql           = "0.13.0"
      }
    }
  }
}
