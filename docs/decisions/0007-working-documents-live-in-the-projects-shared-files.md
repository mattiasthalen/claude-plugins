# ADR-0007 — Working documents live in the project's shared files; a change commits only lasting records

**Status:** Accepted (2026-12-09); partly superseded by [ADR-0010](0010-an-epic-ships-as-a-stack-of-slices.md) (where records land, 2026-12-10) · **Supersedes:** [ADR-0003](0003-working-documents-stay-out-of-the-repository.md)

## Context

ADR-0003 kept a change's working documents in the session scratchpad and committed only ADRs, the assumptions record and the lexicon. It rejected the project Library because it existed only in project threads. Under ADR-0004 every stage runs as its own Claude Code project thread and hands its output to the next; a scratchpad dies with its session. The design stage also drafts a usage guide for teammates who use and maintain the functionality, which outlives the change.

## Decision

Working documents live in the project's shared files, one folder per stage and epic: `scope/`, `design/`, `plan/`, `build/` and `walkthrough/<epic>/`; walkthroughs of a teammate's pull request go in `walkthrough/review/`. They are never committed.

A change commits only lasting records: ADRs, the assumptions record, the lexicon and the epic's usage guide, at the path the project's usage-guide setting names. Each ADR, lexicon change and assumption lands in the first story pull request that needs it; each usage-guide section lands with the story that ships what it describes.

Rejected:

- **Session scratchpad (ADR-0003):** each stage is its own session; the next could not read it.
- **Shared files in a project, scratchpad elsewhere:** two locations, and the flow runs only in projects.
- **Committing working documents:** they describe one change and go stale when it ships.
- **Usage guide kept in shared files:** teammates read the repository, not the project.

## Consequences

- Working documents outlive their threads and every later stage can read them.
- A usage guide is a document each story keeps true as it changes the functionality.
