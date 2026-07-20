#' Parse Staged Protocol Text using Ollama + Ellmer
#'
#' Reads a YAML schema definition, loads staged text, queries the local LLM,
#' and returns a standardized, structured one-row tibble.

library(ellmer)
library(yaml)
library(jsonlite)
library(tibble)
library(readr)
library(dplyr)

parse_protocol_with_llm <- function(staged_text_path, schema_path, model_name = "qwen2.5:3b") {

  message("--- Step 2: Parsing text with LLM (", model_name, ") ---")

  if (!file.exists(staged_text_path)) stop("Staged text file missing: ", staged_text_path)
  if (!file.exists(schema_path)) stop("Schema configuration file missing: ", schema_path)

  # 1. Load the text and the YAML schema rules
  protocol_text <- readr::read_file(staged_text_path)
  schema_config <- yaml::read_yaml(schema_path)

  # Convert the configuration info to an explicit JSON string for the system prompt instructions
  schema_string <- jsonlite::toJSON(schema_config, auto_unbox = TRUE, pretty = TRUE)

  # 2. Build our system prompt dynamically based on the YAML schema definitions
  system_prompt <- paste(
    "You are an expert clinical data manager and programmer.",
    "Your task is to review clinical trial protocols and extract strict structural metadata.",
    "You MUST extract data that exactly maps to the following key requirements and descriptions:\n",
    schema_string
  )

  # 3. Connect to your local Ollama instance via ellmer
  # We use chat_ollama() and capture structured results with chat_structured()
  chat <- chat_ollama(
    model = model_name,
    system_prompt = system_prompt,
    echo = "none" # Suppress live terminal streaming during background execution
  )

  # 4. Map the properties from your YAML file to define ellmer's schema engine
  # This enforces JSON validation at the API/model interface layer
  ellmer_properties <- lapply(schema_config$properties, function(prop) {
    if (prop$type == "integer") {
      type_integer(description = prop$description)
    } else if (prop$type == "array") {
      type_array(description = prop$description, items = type_string())
    } else {
      type_string(description = prop$description)
    }
  })

  # Define the final target structure shape
  protocol_structure <- do.call(type_object, ellmer_properties)

  # 5. Query the model to abstract data matching your structure definitions
  user_prompt <- paste(
    "Analyze the following clinical protocol snippet or text body.",
    "Extract all relevant variables requested in your system instructions:\n\n",
    protocol_text
  )

  # chat_structured guarantees a clean R list matching the type layout
  extracted_list <- chat$chat_structured(
    text = user_prompt,
    type = protocol_structure
  )

  # 6. Transform the list object into a clean standard data frame row
  # Array vectors (like inclusion rules) are collapsed to single strings for clean CSV storing
  cleaned_list <- lapply(extracted_list, function(val) {
    if (length(val) > 1) paste(val, collapse = "; ") else val
  })

  new_record <- as_tibble(cleaned_list) |>
    mutate(
      source_file = basename(staged_text_path) |> stringr::str_remove("_staged.txt"),
      extraction_timestamp = Sys.time()
    ) |>
    relocate(source_file, extraction_timestamp)

  return(new_record)
}
