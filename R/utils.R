#' Sync Schema Files (YAML and JSON)
#'
#' Compares modification times of the YAML and JSON schema files,
#' and synchronizes them so they always match, preserving the latest changes.

library(yaml)
library(jsonlite)

sync_schema <- function(yaml_path = "config/protocol_schema.yml",
                        json_path = "config/protocol_schema.json") {

  # Ensure the config directory exists
  if (!dir.exists(dirname(yaml_path))) dir.create(dirname(yaml_path), recursive = TRUE)

  yaml_exists <- file.exists(yaml_path)
  json_exists <- file.exists(json_path)

  # Case 1: Both exist - check which one is newer
  if (yaml_exists && json_exists) {
    yaml_time <- file.info(yaml_path)$mtime
    json_time <- file.info(json_path)$mtime

    if (yaml_time > json_time) {
      # YAML is newer -> overwrite JSON
      message("→ config/protocol_schema.yml is newer. Syncing to JSON...")
      schema_list <- yaml::read_yaml(yaml_path)
      jsonlite::write_json(schema_list, json_path, pretty = TRUE, auto_unbox = TRUE)
    } else if (json_time > yaml_time) {
      # JSON is newer -> overwrite YAML
      message("→ config/protocol_schema.json is newer. Syncing to YAML...")
      schema_list <- jsonlite::read_json(json_path)
      yaml::write_yaml(schema_list, yaml_path)
    }

    # Case 2: Only YAML exists (Initial setup or user deleted JSON)
  } else if (yaml_exists && !json_exists) {
    message("→ Generating missing config/protocol_schema.json from YAML...")
    schema_list <- yaml::read_yaml(yaml_path)
    jsonlite::write_json(schema_list, json_path, pretty = TRUE, auto_unbox = TRUE)

    # Case 3: Only JSON exists
  } else if (!yaml_exists && json_exists) {
    message("→ Generating missing config/protocol_schema.yml from JSON...")
    schema_list <- jsonlite::read_json(json_path)
    yaml::write_yaml(schema_list, yaml_path)

  } else {
    stop("Error: Neither protocol_schema.yml nor protocol_schema.json was found in config/.")
  }
}
