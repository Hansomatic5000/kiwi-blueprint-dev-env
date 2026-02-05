[CmdletBinding()]
param(
  [Parameter(Mandatory = $true, Position = 0)]
  [ValidateSet("setup","lint","format","test","run","smoke","docker-build","docker-run","docker-test")]
  [string]$Task
)

$ErrorActionPreference = "Stop"

$ROOT = Split-Path -Parent $MyInvocation.MyCommand.Path
$PY   = Join-Path $ROOT ".venv\Scripts\python.exe"
$API  = Join-Path $ROOT "api"

function Require-Venv {
  if (-not (Test-Path $PY)) { throw "Missing .venv at repo root. Run: .\tasks.ps1 setup" }
}

switch ($Task) {
  "setup" {
    py -3.10 -m venv (Join-Path $ROOT ".venv")
    & $PY -m pip install --upgrade pip
    & $PY -m pip install -r (Join-Path $ROOT "api\requirements.txt") -r (Join-Path $ROOT "api\requirements-dev.txt")
    Write-Host "Setup complete."
  }

  "lint"   { Require-Venv; & $PY -m ruff check api; Write-Host "All checks passed!" }
  "format" { Require-Venv; & $PY -m ruff format api }
  "test"   { Require-Venv; & $PY -m pytest -q api }

  "run" {
    Require-Venv
    $env:PORT = "8000"
    Push-Location $API
    try {
      & $PY -m uvicorn app.main:app --reload --host 127.0.0.1 --port $env:PORT
    } finally {
      Pop-Location
    }
  }

  "smoke" {
    $base = "http://127.0.0.1:8000"
    $h = irm "$base/healthz" -UseBasicParsing
    if ($h.status -ne "ok") { throw "healthz failed" }

    $r = irm "$base/readyz" -UseBasicParsing
    if ($r.status -ne "ok") { throw "readyz failed" }

    $v = irm "$base/version" -UseBasicParsing
    if (-not $v.version) { throw "version failed: missing version" }

    Write-Host "Smoke OK: version=$($v.version) commit=$($v.commit)"
  }

  "docker-build" { docker build -t human-id-api:dev -f api/Dockerfile api }
  "docker-run"   { docker run --rm -p 8080:8080 human-id-api:dev }
  "docker-test"  { docker build -t human-id-api:test --target test -f api/Dockerfile api; docker run --rm human-id-api:test }
}
