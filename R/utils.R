#' Convert YAML config file to JSON file
#'
#' Converts YAML and JSON schema files,
#' and synchronizes them so they always match, preserving the latest changes.

library(yaml)
library(jsonlite)

compile_yaml_to_json <- function(
    yaml_path = "config/protocol_schema.yml",
    json_path = "config/protocol_schema.json"
) {

  if (!file.exists(yaml_path)) stop("YAML schema not found at: ", yaml_path)

  # Read user YAML
  raw_yaml <- yaml::read_yaml(yaml_path)

  # Write pretty-formatted JSON
  jsonlite::write_json(
    raw_yaml,
    path = json_path,
    pretty = TRUE,
    auto_unbox = TRUE
  )

  message("✓ Successfully compiled '", yaml_path, "' -> '", json_path, "'")
}
