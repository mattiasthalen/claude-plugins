---
name: "delivering-epics"
description: "Delivery map for new work, one thread per stage: scope, design, plan, build, walkthrough. Load when starting, running or handing off a Scope, Design, Plan, Build, Walkthrough or Spike thread, or coordinating new work."
---

New work (features and chores) moves through five stages, each its own thread. Research, bug analysis and reviews run as single threads outside this pipeline. This skill is the **map**: find your stage, load its skill, meet its **done** bar, report. Stage order and who starts the next thread live here only, for the coordinator; stage skills end at their report. Rules below apply to every stage.

## Stages

| Stage | Thread title | Load | Hands off to |
|---|---|---|---|
| 1. Scope | `Scope: <epic>` | `scoping-epics` | Design |
| 2. Design | `Design: <epic>` | `designing-epics` | Plan |
| 3. Plan | `Plan: <epic>` | `planning-epics` | one Build per story, each started as soon as its base exists |
| 4. Build | `Build (i/n) <epic>: <story>` | `building-stories` | Walkthrough |
| 5. Walkthrough | `Walkthrough (i/n) <epic>: <story>` | `making-walkthroughs` + Walkthrough below | Build |
| Spike | `Spike: <question>` | Spikes below | Design |

## Project settings and rules

- The project's instructions hold its **project settings** (tracker, walkthrough, design system, usage guide, narration) and its **Project rules**, each rule tagged with a stage or `all`. A `Set up project` thread gathers them with `setting-up-projects` and the coordinator writes them on the owner's yes; ask the coordinator for one when they are missing.
- Every stage: follow project rules tagged with your stage or all. A project rule that contradicts a step in a skill wins.
- A stage needing an unset setting asks the owner for the value, then proposes adding it to the instructions via the coordinator. Never guess one.
- Ticket types are epic, story, task and subtask; the tracker setting maps them to the tool.

## Roles

- **Coordinator** only coordinates: starts and steers threads, relays news to the thread that owns it, never does the work.
- **Stage thread** owns its stage and its tickets. Done: it reports its deliverable to the coordinator. It never starts a thread itself.
- **Coordinator** on a stage report: starts the next stage per Stages, passing the deliverable. On the plan's report it starts each build as soon as its base (main or the story below) exists; no cap on open PRs.
- **Resolve** your thread the moment its report is sent (build: once the owner approves its walkthrough).

## Naming

- Thread titles: as in Stages.
- Only build threads branch. One story = one PR = one branch: `<story-key>-<story-kebab>` (e.g. `95-install-from-marketplace`). Never thread or session ids.
- Names are **intent-revealing**, in the domain's **ubiquitous language**: every folder, type, method and field says what the thing is or does. Archiving a document is `Document.Archive()`. Meeting a name that describes mechanism (`setArchivedFlag()`, `archived = true`), propose the intent-revealing one.

## Spikes

Answer one design question, following project rules tagged `spike` or all. Report findings to the design thread, then resolve.

## Walkthrough

**Done:** the walkthrough page is reported; the Walkthrough thread resolves. The coordinator passes the page to the build thread, whose draft PR is already open; the owner approves the walkthrough there.

Scope and design threads may also ask for a walkthrough of a story or a design, and review threads of a teammate's PR, for the owner to watch before reading it.

## Stack

The epic is one PR stack: each story's branch is based on the story below it, the first on main. A fix on a lower story reopens the build threads above it, resolved or still running, from the bottom up: the coordinator wakes the one directly above, which rebases on its base and reports once pushed, then the next; each walkthrough is re-run.

## Ready

PRs stay draft. When every walkthrough of the epic is approved, the coordinator wakes each build thread to mark its PR ready for review and move its ticket.

## Tracker sync

Each thread keeps its own tickets current:
- PR marked ready (never on draft): ticket to the tracker setting's review status.
- Owner says blocked or paused: tickets to the tracker setting's blocked / paused status.

## Leave it better

On any ticket work, screen the columns the tracker setting names for tickets the same change could close. Propose them to the owner; fold in only on their go.

## Delivery end

When every build PR of the epic is ready or merged, remind the owner to run `/retro` on each thread involved (scope, design, spikes, plan, builds, walkthroughs), linking each.
