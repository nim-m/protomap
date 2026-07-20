#' Extract Raw Text from Protocol Documents
#'
#' Reads documents from data/raw_protocols/, strips the text, and saves
#' a staging text file for the LLM parser.

library(pdftools)
library(stringr)
library(readr)

extract_protocol_text <- function(input_file_path) {

  if (!file.exists(input_file_path)) {
    stop("Target file not found: ", input_file_path)
  }

  message("--- Step 1: Extracting raw text from ", basename(input_file_path), " ---")

  # Detect file type and extract text
  file_ext <- tolower(tools::file_ext(input_file_path))

  raw_text <- switch(
    file_ext,
    "pdf"  = {
      pages <- pdftools::pdf_text(input_file_path)
      paste(pages, collapse = "\n")
    },
    "txt"  = {
      readr::read_file(input_file_path)
    },
    stop("Unsupported file format! Please supply a .pdf or .txt file.")
  )

  # Standard cleanup: Remove excessive consecutive whitespaces/newlines to save context tokens
  cleaned_text <- raw_text |>
    stringr::str_replace_all("\\s+", " ") |>
    stringr::str_replace_all("\n+", "\n") |>
    stringr::str_trim()

  if (nchar(cleaned_text) == 0) {
    warning("Extracted text is empty. The PDF might be scanned images rather than text.")
  }

  # Create a corresponding filename for the staging area
  base_name <- tools::file_path_sans_ext(basename(input_file_path))
  staging_path <- file.path("data/raw_protocols", paste0(base_name, "_staged.txt"))

  readr::write_file(cleaned_text, staging_path)
  message("Success: Staged raw text saved to ", staging_path)

  return(staging_path)
}
