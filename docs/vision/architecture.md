# Architektur-Zielbild (Stand Q1/2026)

## Plattformaufbau
- Frontend: Flutter (Clean Architecture)
- Backend (aktuell): Firebase Functions
- Backend (Ziel): Cloud Run + FastAPI (Python), modularisiert, API-first
- Datenhaltung:
  - Nutzer- & App-Daten: PostgreSQL (Geplant)
  - Realtime Features: Firestore (Übergangsweise)
  - Analytics: BigQuery (evtl. ClickHouse optional)

## Technologische Entscheidungen
- Multi-Tenant-Fähigkeit: mandantenfähige Architektur, rollenbasiertes Zugriffssystem
- KI-Integration: GPT-Agents (Plan → Task → PR), später auch Onboard-AI für Nutzer
- Agentensteuerung: Codex/OpenSWE über GitHub PRs mit Tests, Genehmigung & CI

## Roadmap-Prinzipien
- Codex erledigt repetitive, getestete Tasks (70–85%)
- Manuelle Tasks nur bei Architektur, Security, Business-Critical Decisions
