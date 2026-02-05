# Project Environment Blueprint (FastAPI)

## Purpose
This repository contains a **production-grade development environment blueprint**
for FastAPI-based backends.
It is designed to be reused across multiple projects (Flutter backends, APIs,
microservices, prototypes, and production systems).

## What this blueprint guarantees
- Deterministic Python environment via `.venv`
- Unified developer commands via `tasks.ps1`
- Linting & formatting with Ruff
- Testing with Pytest
- Production parity via Docker (multi-stage, non-root)
- CI-ready structure
- Clean Git line-ending normalization

## Core tooling
- Python 3.10
- FastAPI
- Ruff (lint + format)
- Pytest
- Docker (multi-stage build)
- PowerShell task runner

## How to reuse this blueprint
1. Copy the repository or use it as a template
2. Rename project-specific identifiers
3. Keep:
   - `.venv` workflow
   - `tasks.ps1`
   - `api/` structure
   - Dockerfile pattern

## What is project-specific
- Business logic inside `api/app`
- API routes & models
- Environment variables
- Deployment targets

## Blueprint version
- Tag: env-blueprint-fastapi-v1
- Status: Stable / Reusable
