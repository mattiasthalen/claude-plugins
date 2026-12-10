# ADR-0009 — Each thread owns its artifacts; a gap goes back to the stage that wrote it

**Status:** Accepted (2026-12-10)

## Context

In code-projects each stage runs as its own thread and hands its output to the next. Under 0.1.0 a build thread that found an ambiguity in its brief resolved it with the owner and carried on, so the brief, the plan and the design tree stopped describing what was built. With slices, one design brief feeds several build threads at once, and a change one of them makes reaches the others mid-flight.

## Decision

Each thread owns its artifacts: briefs, design trees, plans, records, slice briefs, and the code on its own branch. No thread edits an artifact another thread wrote. A pull request's state, a ticket's status, and a view rebuilt from the tracker each time (such as the triage board) are not artifacts; more than one thread may change them.

A gap a build finds in its brief, wording included, goes back up the stages: the build stops on it and reports to the coordinator; the coordinator reopens design, which closes the gap with the owner and updates its tree and epic brief; then plan, which re-cuts the briefs of the slices the gap touches; then those slices' builds, lowest first. Design and plan never edit tickets; a decision that changes a story goes to the scope thread through the coordinator, and scope reviews its stories before filing them so plan needn't merge any.

Rejected:

- **A build edits its own brief after the owner answers:** the design brief and plan stop matching the code, and the next reader cannot tell which is true.
- **One shared design brief read by every build:** one home per fact, but an edit reaches builds that are already running.
- **A shortcut for one-line wording gaps:** the owner chose to be strict; every gap goes up.
- **Ownership over ticket status:** a status is shared state, not a document; one writer would add a hand-off for every move.

## Consequences

- A one-word gap costs three reopened threads (design, plan, build). That is intended: the flow is a team of agents, and the coordinator wakes the threads that need to talk to each other and facilitates.
- Every artifact has one writer, so a reader trusts the latest version without checking who changed it.
- Setup reads project memory but never edits it, since memory lines are other threads' writing; cleanup waits for a skill of its own.
