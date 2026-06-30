# ProtoMap
Parse clinical protocol metadata using a schema-driven LLM workflow to power a structured table and analytics dashboard.

## Workflow Plan 
```text
Protocol PDFs / Docs
       │
       ▼  (via pdftools or doconv)
Raw Text Extraction
       │
       ▼  (via ellmer + Ollama)
Structured JSON (Schema-Enforced)
       │
       ▼  (via jsonlite + tidyverse)
Standardized R Data Frame / CSV
       │
       ▼  (via Quarto)
Comparative Dashboard for Programmers
```
