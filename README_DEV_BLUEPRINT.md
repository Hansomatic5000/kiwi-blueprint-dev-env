# Dev Blueprint (Backend)

## Quickstart
1) Setup:
   .\tasks.ps1 setup

2) Quality:
   .\tasks.ps1 lint
   .\tasks.ps1 test

3) Docker Test:
   .\tasks.ps1 docker-test

## What this repo guarantees
- Reproducible Python env via repo-local .venv
- Ruff formatting + linting
- Pytest
- Docker build + test stage
- Line endings normalized (.gitattributes)

## Notes
- Do not paste markdown fences (```powershell) into terminal.
