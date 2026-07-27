# run_pipeline.R
source("R/utils.R")
source("R/01_pdf_extractor.R")
source("R/02_llm_parser.R")

# specify whether to use specified model or ChatGPT enterprise
using_ellmer <- TRUE

# 2. Run the rest of your pipeline using the guaranteed JSON file
staged_text <- extract_protocol_text("data/raw_protocols/new_trial_protocol.pdf")

# 3. Convert config file from YAML to JSON
compile_yaml_to_json(
  yaml_path = "config/protocol_schema.yml",
  json_path = "config/protocol_schema.json"
)

# 4. Use LLM to parse protocol text and obtain data frame
if (using_ellmer) {
  new_record <- parse_protocol_with_llm(
    staged_text_path = staged_text,
    schema_path      = "config/protocol_schema.json" # Point directly to the clean JSON!
  )
} else {
  # generate prompt to be pasted into
  build_chatgpt_prompt(
    staged_text_path = "data/raw_protocols/protocol_example_01_staged.txt"
  )
}

new_record <- parse_protocol_with_llm(
  staged_text_path = staged_text,
  schema_path      = "config/protocol_schema.json" # Point directly to the clean JSON!
)


# trial runs

trial1 <- parse_protocol_with_llm(
  staged_text_path = "data/raw_protocols/protocol_example_01_staged.txt",
  schema_path = "config/protocol_schema.json"
)
