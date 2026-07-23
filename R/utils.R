# 1. Convert YAML config file to JSON file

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


# 2. Generate prompt using custom YML for non-ellmer route

library(readr)

build_chatgpt_prompt <- function(
    staged_text_path,
    yaml_schema_path = "config/protocol_schema.yml",
    output_txt_path  = "config/ready_prompt.txt"
) {

  if (!file.exists(staged_text_path)) stop("Staged text missing: ", staged_text_path)
  if (!file.exists(yaml_schema_path)) stop("YAML schema missing: ", yaml_schema_path)

  # Load protocol text and raw YAML schema
  protocol_text <- readr::read_file(staged_text_path)
  schema_yaml   <- readr::read_file(yaml_schema_path)

  # Extract trial ID/filename context for prompt instruction
  file_stub <- tools::file_path_sans_ext(basename(staged_text_path))

  # Construct copy-paste prompt
  full_prompt <- paste0(
    "You are an expert clinical data manager and statistical programmer.\n",
    "Review the clinical protocol text provided below and extract all required trial metadata, endpoints, and data collection forms.\n\n",
    "=== INSTRUCTIONS ===\n",
    "1. Extract records strictly matching the field rules defined in the YAML schema.\n",
    "2. Output the result ONLY as clean, raw CSV data.\n",
    "3. Include the exact header row matching the schema keys:\n",
    "   trial_id,category,element,endpoint_level,endpoint_domain,form_type,form_standard,description\n",
    "4. Do NOT include markdown code blocks (e.g., do NOT wrap in ```csv), and do NOT include any conversational text before or after the CSV.\n",
    "5. Use empty strings or NA for fields that do not apply to a specific row (e.g., endpoint_level for a Data Collection Form).\n\n",
    "=== SCHEMA DEFINITION (YAML) ===\n",
    schema_yaml, "\n\n",
    "=== CLINICAL PROTOCOL TEXT ===\n",
    protocol_text
  )

  # Save to file
  dir.create(dirname(output_txt_path), showWarnings = FALSE, recursive = TRUE)
  readr::write_file(full_prompt, output_txt_path)

  message("----------------------------------------------------------------------")
  message("✓ Prompt successfully generated at: ", output_txt_path)
  message("  Copy all contents from this file and paste directly into ChatGPT.")
  message("----------------------------------------------------------------------")
}
