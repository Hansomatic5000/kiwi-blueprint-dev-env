# Codex-Task-Backlog (Q1–Q2 2026)

| Task-ID | Titel | Input-Dateien | Output | Done-Kriterien |
|--------|-------|----------------|--------|----------------|
| T001 | Cloud Functions entfernen, FastAPI-Gerüst aufsetzen | functions/ | api/ | GET /status verfügbar |
| T002 | Auth-Service modularisieren | lib/services/auth_service.dart | auth/, middleware/ | JWT Handling getrennt, Tests grün |
| T003 | Firestore-Modell in SQL übersetzen | lib/models/, Firestore-Rules | db/schema.sql, orm/ | Entitäten abgebildet, SQL migriert |
| T004 | Analytics an BigQuery anbinden | lib/analytics/ | analytics_streamer.py | Events gespeichert, Tests erfolgreich |
| T005 | Prompt Layer für GPT vorbereiten | prompts/, lib/agent/ | prompt_adapter.py | OpenAI & Vertex-kompatibel |
