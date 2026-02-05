param(
  [Parameter(Mandatory=$true)]
  [ValidateSet("lint","format","test","docker-test","docker-run","docker-build","setup")]
  [string]$Task
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$ApiDir   = Join-Path $RepoRoot "api"
$Py       = Join-Path $ApiDir ".venv\Scripts\python.exe"

function Require-Python {
  if (-not (Test-Path $Py)) {
    throw "api\.venv not found. Run: .\tasks.ps1 setup"
  }
}

switch ($Task) {
  "setup" {
    py -3.10 -m venv "$ApiDir\.venv"
    & $Py -m pip install --upgrade pip
    & $Py -m pip install -r "$ApiDir\requirements.txt"
    & $Py -m pip install -r "$ApiDir\requirements-dev.txt"
    Write-Host "Setup complete."
  }

  "lint" {
    Require-Python
    & $Py -m ruff check "$ApiDir"
    Write-Host "All checks passed!"
  }

  "format" {
    Require-Python
    & $Py -m ruff format "$ApiDir"
  }

  "test" {
    Require-Python
    & $Py -m pytest -q "$ApiDir"
  }

  "docker-build" {
    docker build -t human-id-api:dev -f api/Dockerfile api
  }

  "docker-run" {
    docker run --rm -p 8080:8080 human-id-api:dev
  }

  "docker-test" {
    docker build -t human-id-api:test --target test -f api/Dockerfile api
    docker run --rm human-id-api:test
  }
}
