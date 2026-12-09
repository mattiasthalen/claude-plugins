# ADR-0004 — code-projects replaces sdlc

**Status:** Accepted (2026-12-09) · **Supersedes:** [ADR-0001](0001-sdlc-is-a-flow-skill-and-an-intent-skill-that-delegate-every-step.md), with [ADR-0006](0006-skill-lines-are-earned-after-delivery.md)

## Context

ADR-0001 made `sdlc`, a flow skill and an `intent` skill, the marketplace's delivery flow. Mattias's work moved to a five-stage flow run in Claude Code projects, one thread per stage under a coordinator, held as account skills that were unversioned, not installable, and overlapped `sdlc`.

## Decision

The `code-projects` plugin holds Mattias's way of working in Claude Code projects: a setup skill, the map the coordinator loads, one skill per stage, and the walkthrough skill. It replaces `sdlc`, which is removed with its eval suite. The marketplace renames `sdlc` to `code-projects`, so existing installs move over.

Rejected:

- **Keeping `sdlc` beside it:** two flows and no rule for which to install.
- **Rebuilding `sdlc` under its own name:** the name says software lifecycle; the flow is for any work in a Claude Code project, and the recorded history would reuse `sdlc` with a new meaning.

## Consequences

- `intent` and the `sdlc` flow skill are gone; their eval cases go with them.
- The flow needs a Claude Code project.
