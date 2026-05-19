# /Users/joey/oMLX-vMLX-LLM-Models

## Structure

| Directory       | Purpose                                      | Git   |
|-----------------|----------------------------------------------|-------|
| `src/`         | Package code that ships                      | ✅    |
| `tests/`       | Test suite                                   | ✅    |
| `notes/`       | Persistent markdown notes & decisions        | ✅    |
| `data/`        | Raw, processed, and external data            | 🚫    |
| `output/`      | Generated figures, tables, reports           | 🚫    |
| `experiments/`  | Time-stamped experiment folders              | 🚫    |
| `_inbox/`      | Catch-all junk drawer (purge monthly)        | 🚫    |

## Getting Started

```bash
# Python
python3 -m venv .venv && source .venv/bin/activate
pip install -e .

# R
R -e 'renv::init(".renv")'  
```
