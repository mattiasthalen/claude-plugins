---
name: "delivering-epics"
description: "Delivery map for new work, one thread per stage: scope, design, plan, build, walkthrough. Load when starting, running or handing off a Scope, Design, Plan, Build, Walkthrough, Spike or Triage thread, or coordinating new work."
---

New work (features and chores) moves through five stages, each its own thread. Beside the stages, and not one of them, a daily `Triage <date>` thread keeps the tracker in step with the work (Triage). Research, bug analysis and reviews run as single threads outside this pipeline. This skill is the **map**: find your stage, load its skill, meet its **done** bar, report. Stage order and who starts the next thread live here only, for the coordinator; stage skills end at their report. Rules below apply to every stage.

## Stages

| Stage | Thread title | Load | Hands off to |
|---|---|---|---|
| 1. Scope | `Scope: <epic>` | `scoping-epics` | Design |
| 2. Design | `Design: <epic>` | `designing-epics` | Plan |
| 3. Plan | `Plan: <epic>` | `planning-epics` | one Build per slice, each started as soon as its base (the default branch or the slice below) exists |
| 4. Build | `Build (i/n) <epic>: <slice name>` | `building-stories` | Walkthrough |
| 5. Walkthrough | `Walkthrough (i/n) <epic>: <slice name>` | `making-walkthroughs` + Walkthrough below | Build |
| Spike | `Spike: <question>` | Spikes below | Design |
| Triage, daily, not a stage | `Triage <date>` | `triaging-tickets` + Triage below | none |

## Project settings and rules

- The project's instructions hold its **project settings** (tracker, walkthrough, design system, usage guide, narration, triage) and its **Project rules**, each rule tagged with a stage, `spike`, `triage`, or `all`. A `Set up project` thread gathers them with `setting-up-projects` and the coordinator writes them on the owner's yes; ask the coordinator for one when they are missing.
- Every stage: follow project rules tagged with your stage or all. Project rules may be tagged `triage`, and an `all` rule binds Triage threads too. A project rule that contradicts a step in a skill wins.
- Project memory that contradicts the project's `## Delivering epics` block, or a skill step no project rule overrides: ask the owner which wins, and follow neither until he answers. Memory that repeats a block rule is no conflict.
- A thread needing an unset setting asks the owner for the value, then proposes adding it to the instructions via the coordinator. Never guess one.
- Ticket types are epic, story, task and subtask; the tracker setting maps them to the tool.

## Roles

- **Coordinator** only coordinates: starts and steers threads, relays news to the thread that owns it, never does the work.
- **Stage thread** owns its stage and its tickets. Done: it reports its deliverable to the coordinator. It never starts a thread itself.
- **Ownership.** Each thread owns its artifacts: briefs, design trees, plans, records, slice briefs, and the code on its own branch. No thread edits an artifact another thread wrote. A PR's state, a ticket's status, and a view rebuilt from the tracker each time (such as the triage board) are not artifacts; more than one thread may change them.
- **Gap.** A build that finds a gap in its slice brief, wording included, stops work on it and reports it to the coordinator. The coordinator reopens design, which closes the gap with the owner and updates its tree and epic brief; then plan, which re-cuts the briefs of the slices the gap touches; then those slices' build threads, lowest first.
- **Coordinator** on a stage report: starts the next stage per Stages, passing the deliverable. On the plan's report it starts each build as soon as its base (the default branch or the slice below) exists; no cap on open PRs.
- **Resolve** your thread the moment its report is sent (build: once the owner approves its walkthrough).

## Naming

- Thread titles: as in Stages.
- Only build threads branch. One slice = one PR = one branch: `<epic-key>-<epic-topic>/slice-<n>`, the epic key in the format the tracker setting names (e.g. `M-3-fixes-from-first-real-use/slice-1`). Plan picks the epic topic once. Never a story key, thread or session id.
- Names are **intent-revealing**, in the domain's **ubiquitous language**: every folder, type, method and field says what the thing is or does. Archiving a document is `Document.Archive()`. Meeting a name that describes mechanism (`setArchivedFlag()`, `archived = true`), propose the intent-revealing one.

## Spikes

Answer one design question, following project rules tagged `spike` or all. Report findings to the design thread, then resolve.

## Walkthrough

**Done:** the walkthrough page is reported; the Walkthrough thread resolves. The coordinator passes the page to the build thread, whose draft PR is already open; the owner approves the walkthrough there.

Scope and design threads may also ask for a walkthrough of a story or a design, and review threads of a teammate's PR, for the owner to watch before reading it.

## Stack

The epic is one PR stack: slice 1's branch is based on the default branch, slice n's on slice n-1, and each PR targets the slice below. A fix on a lower slice reopens the build threads above it, resolved or still running, from the bottom up: a build that pushes a fix or a rebase reports its branch head before and after the push; the coordinator relays both to the one directly above, which runs `git rebase --onto <new-head> <old-head>`, never a merge, re-runs its tests, pushes and reports its own heads; then the next. Each walkthrough is re-run.

A slice is **built** once its walkthrough is approved. A built slice's stories never move to another slice; a fix in place changes only its own stories and adds no acceptance criteria. New work from a gap goes to an unbuilt slice or a new slice on top. When a re-cut renames a slice, the coordinator renames its threads and its build renames its PR; when it adds or removes a slice, n changes in every `(i/n)` title, so the coordinator renames the affected threads.

The owner merges the whole stack at once with `gh stack`, from the top; the stack merges all or nothing. Build threads never rebase after a merge.

## Ready

PRs stay draft. When every walkthrough of the epic is approved, the coordinator wakes each build thread to mark its PR ready for review and move each story it closes, then tells the owner to merge (Stack).

## Tracker sync

Each thread keeps its own tickets current.
- PR marked ready (never on draft): every story it closes to the tracker setting's review status.
- Owner says blocked or paused: tickets to the tracker setting's blocked / paused status. A thread moving a ticket on the owner's word comments "moved on the owner's word" on it, so triage counts it as his move.

## Triage

When the triage setting is written, the coordinator creates one recurring scheduled task for itself at the triage setting's start time, every day, weekends included, in the setting's time zone; its prompt says: load `delivering-epics`, start today's `Triage <date>`, and resolve the previous day's. When the setting is changed, the coordinator deletes its earlier morning task before creating the new one; when the setting is removed, it deletes the morning task. On each morning wake it starts `Triage <date>`, which loads `triaging-tickets`, unless a `Triage <date>` for that date already exists, and resolves the previous day's `Triage <date>` thread. Asked for triage, it points the owner to today's thread. With the triage setting unset, no triage runs: the coordinator asked for triage asks the owner for the setting.

## Leave it better

On any ticket work, screen the columns the tracker setting names for tickets the same change could close. Propose them to the owner; fold in only on their go.

## Delivery end

On its wakes, the first time the coordinator's thread list shows every slice PR of an epic merged, it reminds the owner once to call the retro skill in the coordinator chat. The flow never runs a retro itself.

## Setup re-run

After any thread resolves, the coordinator compares the installed code-projects version, read from the installed plugin's `plugin.json` (never a checkout of the plugin's repository), with the block's `Set up with code-projects` line. When the installed one is newer, comparing each dotted part as a number, or the block has no such line, it nudges the owner to re-run setup, naming both versions, at most once an hour, judged from its own chat. Installed older or equal: no nudge. The nudge never holds or delays a thread, and nothing is stored.
