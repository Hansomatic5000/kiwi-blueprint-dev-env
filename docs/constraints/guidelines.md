# Coding-Guidelines für Codex-Agenten

## Do
- Immer mit Tests arbeiten (Flutter-Tests, ggf. Python Unit Tests)
- Branch pro Task (eature/TASK-ID-description)
- Pull Request mit Beschreibung & Diff
- Änderungen mit Linter & Formatter prüfen
- Vorher bestehende Tests nicht brechen

## Don't
- Niemals direkt auf main pushen
- Keine Hotfixes ohne PR
- Keine CI-Umgehung
- Kein Logging in Prod ohne Absicherung

## Stil
- Dartfmt / Black (je nach Sprache)
- Clean Architecture Struktur einhalten
- Service Layer = testbar, keine externen Abhängigkeiten
