param(
  [Parameter(Mandatory=$true)]
  [ValidateSet("lint","format","test","run","docker-build","docker-run","docker-test")]
  [string]$Task
)

$ErrorActionPreference = "Stop"

function Get-Python() {
  if (Test-Path ".\.venv\Scripts\python.exe") { return ".\.venv\Scripts\python.exe" }
  return "python"
}

$PY = Get-Python

switch ($Task) {
  "lint" {
    & $PY -m ruff check api
  }
  "format" {
    & $PY -m ruff format api --check
  }
  "test" {
    & $PY -m pytest -q api
  }
  "run" {
    Push-Location api
    & $PY -m uvicorn app.main:app --reload --port 8000
    Pop-Location
  }
  "docker-build"{
    docker build -t human-id-api:dev -f api/Dockerfile api
  }
  "docker-run"{
    docker run --rm -p 8080:8080 human-id-api:dev
  }
  "docker-test"{
    docker build -t human-id-api:test --target test -f api/Dockerfile api
    docker run --rm human-id-api:test
  }
}
