---
name: "triaging-tickets"
description: "Daily triage beside delivering-epics: runs the `Triage <date>` thread, a full triage each morning and hourly checks that keep the owner's tickets in step with their PRs and finished work. Load in a Triage thread."
---

Keep the tracker in step with the work: what it shows done or in review is done or in review, including work finished without a PR. One `Triage <date>` thread a day, weekends included (`delivering-epics`, Triage). Map, roles, and shared rules: `delivering-epics`.

## Settings

Ticket keys and the review, blocked, and paused statuses come from the tracker setting; the morning start time, check hours, time zone, and board location from the triage setting. Name every tool, status, and place from them. Triage setting unset: ask the owner for it (`delivering-epics`, Project settings and rules).

## Sync rules

- **Owner tickets** are the tickets assigned to the owner; triage covers them and their matching PRs only.
- A PR **matches** a ticket when its body closes the ticket or its title names the ticket's key. Read the closing line in the PR's body text, never a link the tracker records: a tracker may ignore closing lines on a PR whose base is not the default branch, as a stacked slice PR's is. Never match on the branch: a slice branch carries the epic key, not a ticket key.
- A ticket's status is not an artifact (`delivering-epics`, Roles, Ownership): the same move from triage and from the thread doing the work is harmless.

| Seen | Move |
|---|---|
| Open non-draft PR matching an open ticket not in review, blocked, or paused | ticket to the review status, automatically (a **synced** move), unless the owner moved it out of review while this PR was open (next row but one) |
| Draft PR | leave the ticket |
| Owner moved a ticket out of review while its non-draft PR is open | flag the stale PR; leave the ticket |
| Merged PR matching a ticket not yet done, or work done without a PR seen in a resolved thread, the project chat, or the coordinator's news | propose Done |
| Ticket in review with no PR matching it | flag it |
| Owner says blocked or paused | leave it to the thread where he says it (`delivering-epics`, Tracker sync) |

A **proposed move** applies only on the owner's go; a move the owner declined is not proposed again until its ticket or PR changes. The **board**, at the triage setting's board location, is the same board every day; update it whenever something changed.

## Steps

1. **Book the day's checks**: create one recurring scheduled task bound to this thread, with `initiation: human_schedule` (the owner set the schedule, through the triage setting): an hourly cron in the triage setting's time zone, limited to its check hours, which fall within one day, and pinned to today's day of month and month in the triage setting's time zone: `CRON_TZ=<zone> 0 <first>-<last hour> <day> <month> *`. One hour is the shortest interval. Keep the task when the harness warns about repeated self check-ins. **Done:** today's check hours are covered, and nothing wakes after them.
2. **Full triage**, at the start time: read the most recent earlier `Triage <date>` thread for its proposed moves the owner left unanswered. If yesterday's task is still listed, its thread stopped waking before its check hours ended: assumption A12 stops holding; report it to the coordinator as a gap, with the task's last run. Then delete every leftover task from an earlier day. Then read every owner ticket and matching PR. Apply the synced moves, update the board, and post the daily report, in this order, dropping each section that is empty:
   - open count by status, with the change since yesterday
   - ready for review
   - in progress, with their PRs
   - blocked
   - paused
   - bugs waiting
   - stale: unchanged for over three weeks
   - since yesterday
   - synced
   - proposed moves, yesterday's unanswered ones again, and the flags that hold now
   - today: two or three suggestions
   - board link

   **Done:** every owner ticket and matching PR checked against the table, every unanswered move proposed again, report posted, and board current.
3. **Hourly check**, on each wake. A wake arrives as a queued notification; read it. Compare owner tickets and matching PRs with the state the last check left, after its own moves, and apply every synced move still due. When an owner ticket or a matching PR changed: update the board and post only what changed, with its flags and proposed moves. Nothing changed: post nothing and leave the board as it is. On the day's last check, delete the task. **Done:** every change since the last check is posted and on the board, or the check is silent; after the last check, the task is gone.
4. **Apply approved moves**: when the owner says go on a proposed move, apply it and update the board.
