# Contributing

## Local workflow
- Create a branch
- Run:
  - .\tasks.ps1 lint
  - .\tasks.ps1 test
- Commit with clear message

## Line endings
Enforced via .gitattributes:
- LF for code/config/docker
- CRLF for *.ps1 on Windows
