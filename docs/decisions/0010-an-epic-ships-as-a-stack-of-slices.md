# ADR-0010 — An epic ships as a stack of slices, each one pull request of whole stories

**Status:** Accepted (2026-12-10) · **Supersedes:** the where-records-land decision in [ADR-0007](0007-working-documents-live-in-the-projects-shared-files.md)

## Context

code-projects 0.1.0 made every story one branch, one pull request and one walkthrough, with the story's ticket key in the branch name. A single story is rarely usable end to end, and the owner had tied story to pull request only because branches carried the ticket number. ADR-0007 says each ADR, lexicon change and assumption lands "in the first story PR that needs it", which no longer names a pull request once stories group.

## Decision

A story can ship alone, and ships in its slice. A slice is an ordered group of an epic's whole stories that together work end to end: one branch, one pull request, one build thread, one walkthrough. Scope records blocked-by relations between stories in the tracker and never a cycle; plan groups the stories into slices, orders them so no story sits below one that blocks it, names each slice, and cuts one brief per slice from the design's epic brief. A slice is not a ticket and has no tracker relation; its pull request closes each of its stories.

The branch is `<epic-key>-<epic-topic>/slice-<n>`, with the epic key in the format the tracker setting names. Slice 1 is based on the default branch and slice n on slice n-1. Threads sync the stack with `git rebase --onto`, never a merge. The owner merges the whole stack at once. Once a slice's walkthrough is approved, its stories never move to another slice.

Each ADR, lexicon change and assumption lands in the first slice pull request that needs it; each usage-guide section lands with the slice that ships what it describes.

Rejected:

- **Story = pull request (0.1.0):** a single story is rarely usable end to end.
- **A slice ticket type, or one milestone per slice:** a fifth ticket type every tracker would have to map, for grouping the plan already records.
- **A slice is a user journey:** a journey is the order a user takes steps; a slice is the order the team ships, and often spans parts of several journeys.
- **`<epic-key>/<slice-key>-<topic>`, or the full milestone name as epic key:** longer than needed; a bare GitHub milestone number reads like an issue number, hence the tracker setting's `M-<n>`.
- **Moving stories between built slices on a re-cut:** renames threads and pull requests already reviewed.

## Consequences

- A tracker setting must name the epic key format; setup asks for it.
- One walkthrough covers several stories and may run past the usual length.
- A gap that shows a built slice needs a story from a later slice leaves that slice incomplete until the stack merges; the stack merges all or nothing.
