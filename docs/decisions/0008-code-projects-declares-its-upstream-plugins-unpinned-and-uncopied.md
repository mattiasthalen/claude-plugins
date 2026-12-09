# ADR-0008 — code-projects declares its upstream plugins, unpinned and uncopied

**Status:** Accepted (2026-12-09) · **Supersedes:** [ADR-0002](0002-upstream-plugins-follow-their-default-branch-unpinned-and-uncopied.md)

## Context

ADR-0002 listed Tobias Karlsson's `design` and `implementation` and Matt Pocock's `mattpocock-skills` from their own repositories with no `sha`, and had `sdlc` declare them as dependencies. `sdlc` is gone (ADR-0004). Its addenda record that an installed copy follows upstream's `plugin.json` version, and `design` its release tags through `implementation`'s range.

## Decision

The marketplace lists the three from their own repositories with no `sha`. `code-projects` declares them as bare-name dependencies, so installing it installs them. Nothing upstream is copied into this repository.

Rejected:

- **Pinning each to a commit:** every upstream fix waits for a bump here, with drift machinery to maintain.
- **Copying the upstream skills in:** every upstream fix goes through our copy, which can be edited by accident.

## Consequences

- An upstream release can change or break the flow with no change here; the follow-up eval task is where that shows (ADR-0006).
- An installed upstream moves when upstream bumps its version and `claude plugin update` runs; `design` follows its release tags.
