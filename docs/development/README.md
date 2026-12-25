# IONFALL Development Engineering Records

This directory is the canonical engineering record for audits, issues, fixes, decisions, phase execution, and validation performed during IONFALL development.

## Roadmap and phase records
- [12-Phase Development Roadmap](12_PHASE_DEVELOPMENT_ROADMAP.md) — canonical ordered plan, phase scope, exit criteria, and owner approval gates.
- [Phase 2: Realistic Characters](PHASE_02_CHARACTERS.md) — current phase execution record.

The 12-phase roadmap governs the current High-Detail / Realistic development cycle. Work must proceed in order. Do not start the next phase until the current phase exit criteria are met and the project owner explicitly approves the transition. The root [Project Plan](../../PLAN.md) remains the broader product and technical plan.

## Registers
- [Issue Register](ISSUE_REGISTER.md) — permanent issue IDs and current status.
- [Issue History](ISSUE_HISTORY.md) — append-only timestamped lifecycle events.
- [Development Log](DEVELOPMENT_LOG.md) — chronological work and decisions.
- [Audit Register](AUDIT_REGISTER.md) — findings, evidence, severity, and disposition.
- [Fix Register](FIX_REGISTER.md) — code changes, affected paths, commits, and rollback references.
- [QA Register](QA_REGISTER.md) — checks actually executed and their exact outcomes.

## Mandatory issue tracking
Every distinct problem receives a permanent ID such as `E77DJ13`. The ID is never changed or reused. Every discovery, investigation update, fix attempt, verification result, reopening, and resolution receives a new timestamped event in `ISSUE_HISTORY.md`. Historical events are append-only.

Use ISO 8601 timestamps with the explicit Iraq offset `+03:00`. Record the actual discovery time separately from the time it was entered into the register. If an older discovery time is unknown, write `UNKNOWN`; never invent or backdate a time.

A source-code change is not proof of resolution. Use `FIXED IN SOURCE — NOT VERIFIED` until acceptance checks pass. If a fix proves incomplete, reopen the same issue ID and append a new event; never erase its earlier history.

## Evidence rules
- **VERIFIED** means the stated check was actually performed and its evidence is recorded.
- **NOT VERIFIED** means the change or behavior has not been validated by the relevant check.
- **IN PROGRESS** means work is active.
- **BLOCKED** means progress depends on an external requirement or unavailable environment.
- Static code review is not a runtime test. A commit is not proof that a fix works.
- Never record a build, export, test, device run, or CI result unless it actually occurred.
- Keep source paths, commit IDs, platform scope, timestamps, and test names exact.
- Record failures, rejected hypotheses, and inconclusive results; do not hide or re-label them as passes.

## Update policy
Update the issue register and append the lifecycle event in the same task branch as each issue-related change. Preserve historical entries; append corrections rather than silently rewriting history. Do not store secrets, credentials, personal data, or large generated logs here.

## Templates
Use the templates in [templates](templates/) when adding a new audit, issue, fix, or QA record.
