# ADR-0006 — Skill lines are earned after delivery

**Status:** Accepted (2026-12-09) · **Supersedes:** [ADR-0001](0001-sdlc-is-a-flow-skill-and-an-intent-skill-that-delegate-every-step.md), with [ADR-0004](0004-code-projects-replaces-sdlc.md)

## Context

ADR-0001 let a skill line in only with an eval case red without it and green with it, and CLAUDE.md required the eval suite to pass in-session before a pull request. A working change waited a full eval delivery before it shipped.

## Decision

A skill change ships when it works. A following delivery earns or cuts its lines with eval cases, as `evals/README.md` describes. Every delivery that changes a skill files an eval task under its epic.

Rejected:

- **Earning every line before shipping (ADR-0001):** delays a working change by a full eval delivery.
- **A one-off exception for this delivery:** the same delay returns with the next change.

## Consequences

- Between a delivery and its eval task, nothing measures whether a line is needed; skill length stops being a measure of what the agent gets wrong.
- The eval task is the only guard; a skipped task leaves lines unearned.
