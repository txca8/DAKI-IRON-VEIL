# IONFALL Development Engineering Records

This directory is the canonical engineering record for audits, fixes, decisions, and validation performed during IONFALL development.

## Registers
- [Development Log](DEVELOPMENT_LOG.md) — chronological work and decisions.
- [Audit Register](AUDIT_REGISTER.md) — findings, evidence, severity, and disposition.
- [Fix Register](FIX_REGISTER.md) — code changes, affected paths, commits, and rollback references.
- [QA Register](QA_REGISTER.md) — checks actually executed and their exact outcomes.
- [Phase 2: Realistic Characters](PHASE_02_CHARACTERS.md) — current phase record.

## Evidence rules
- **VERIFIED** means the stated check was actually performed and its evidence is recorded.
- **NOT VERIFIED** means the change or behavior has not been validated by the relevant check.
- **IN PROGRESS** means work is active.
- **BLOCKED** means progress depends on an external requirement or unavailable environment.
- Static code review is not a runtime test. A commit is not proof that a fix works.
- Never record a build, export, test, device run, or CI result unless it actually occurred.
- Keep source paths, commit IDs, platform scope, and test names exact.
- Record failures and inconclusive results; do not hide or re-label them as passes.

## Update policy
Update the relevant register and phase report in the same task branch as the code change. Preserve historical entries; append corrections rather than silently rewriting history. Do not store secrets, credentials, personal data, or large generated logs here.

## Templates
Use the templates in [templates](templates/) when adding a new audit, fix, or QA record.
