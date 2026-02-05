\# Contributing



\## API

Run locally:

\- cd api

\- python -m venv .venv

\- .\\.venv\\Scripts\\Activate.ps1

\- python -m pip install -r requirements.txt

\- python -m pip install -r requirements-dev.txt

\- python -m pytest -q



Format/Lint:

\- python -m ruff check .

\- python -m ruff format . --check



\## Pre-commit

\- pre-commit install

\- pre-commit run --all-files
