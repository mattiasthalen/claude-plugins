---
name: "triaging-tickets"
description: "Daily triage beside delivering-epics: runs the `Triage <date>` thread, a full triage each morning and hourly checks that keep the owner's tickets in step with their PRs and finished work. Load in a Triage thread."
---

Keep the tracker in step with the work: what it shows done or in review is done or in review, including work finished without a PR. One `Triage <date>` thread a day, weekends included, `<date>` being ISO `YYYY-MM-DD` in the triage setting's time zone (`delivering-epics`, Triage). Map, roles, and shared rules: `delivering-epics`. The thread stays open all day after its report; the coordinator resolves it the next morning.

## Settings

Ticket keys, the review, blocked, paused, in-progress, and done statuses, the won't-do recipe, and the bug type, if any, come from the tracker setting; the morning start time, check hours, time zone, and board location from the triage setting. Name every tool, status, and place from them. With the triage setting unset no triage runs (`delivering-epics`, Triage).

## Sync rules

- **Owner tickets** are the tickets assigned to the owner; triage covers them and their matching PRs only.
- A PR **matches** a ticket when its body closes the ticket or its title names the ticket's key as a whole key (`#99` never matches `#990`). Read the closing line in the PR's body text, never a link the tracker records: a tracker may ignore closing lines on a PR whose base is not the default branch, as a stacked slice PR's is. Never match on the branch: a slice branch carries the epic key, not a ticket key.
- **The owner's move wins over every sync row.** His move is one his account made, or one commented "moved on the owner's word" by the thread that made it (`delivering-epics`, Tracker sync); count such a move as his.
- A ticket's status is not an artifact (`delivering-epics`, Roles, Ownership): triage and the thread doing the work may both move it.

| Seen | Move |
|---|---|
| Open non-draft PR matching an open ticket not in review, blocked, or paused | ticket to the review status, automatically (a **synced** move) |
| Draft PR | leave the ticket |
| Owner moved a ticket out of review while its non-draft PR is open | leave the ticket; flag the stale PR once, where it is first seen, and not again until the ticket or PR changes |
| Merged PR matching a ticket not yet done, or work done without a PR seen in a resolved thread or the project chat | propose the done status |
| Ticket in review with no PR matching it | flag it |
| Blocked or paused on the owner's word | leave it to the thread where he says it; its comment makes it his move |

A **proposed move** applies only on the owner's go. A move he leaves unanswered is proposed again by the next day's full triage; a move he declined is not proposed again until its ticket or PR changes. Record a declined move, and a stale-PR flag when it is raised, as a comment on its ticket, so later days hold them too; read those comments before proposing or flagging.

The **board** is a view, rebuilt from the tracker each time, so not an artifact: any Triage thread may refresh it. It shows the owner's active tickets (in progress, review, blocked, paused, and selected where the tracker has it) with their PRs, at the triage setting's board location. Refresh the board whenever something changed; when none exists, the first Triage thread creates it.

## Steps

1. **Book the day's checks**: create one recurring scheduled task bound to this thread, with `initiation: human_schedule` (the owner set the schedule, through the triage setting): an hourly cron in the triage setting's time zone, limited to its check hours, which fall within one day, and pinned to today's day of month and month in the triage setting's time zone: `CRON_TZ=<zone> 0 <first>-<last hour> <day> <month> *`. Book only the check hours still ahead; with none left today, book nothing. One hour is the shortest interval. Keep the task when the harness warns about repeated self check-ins. **Done:** today's check hours are covered, and nothing wakes after them.
2. **Full triage**, at the start time:
   - Read the most recent earlier `Triage <date>` thread for the proposed moves the owner left unanswered or declined.
   - If yesterday's task is still listed, yesterday's thread stopped waking before its check hours ended: say so to the owner in the report, with the task's last run (the scheduler keeps only the last). Then delete every leftover task from an earlier day.
   - Read the resolved threads and the project chat since the last full triage (with no earlier full triage, since yesterday's start time), for work done without a PR, then every owner ticket and matching PR.
   - Apply the synced moves, refresh the board, and post the daily report, in this order, dropping each section that is empty:
     - open count by status, with the change since yesterday
     - ready for review
     - in progress, with their PRs
     - blocked
     - paused
     - bugs waiting, only when the tracker setting names a bug type
     - stale: no update for over three weeks
     - since yesterday
     - synced
     - flags
     - proposed moves, yesterday's unanswered ones again
     - today: two or three suggestions
     - board link

   **Done:** every owner ticket and matching PR checked against the table, every unanswered move proposed again, report posted, and board current.
3. **Hourly check**, on each wake. A wake arrives as a queued notification; read it. When the start time falls inside the check hours, skip a wake that fired while the full triage ran; if it was the day's last, still delete the task. Compare owner tickets and matching PRs with the state the last check left, after its own moves, and apply every synced move still due. When an owner ticket or a matching PR changed: refresh the board and post only what changed, with its flags and proposed moves. Nothing changed: post nothing and leave the board as it is. On the day's last check, delete the task. **Done:** every change since the last check is posted and on the board, or the check is silent; after the last check, the task is gone.
4. **Apply approved moves**: when the owner says go on a proposed move, apply it and refresh the board. **Done:** every approved move applied, and the board current.
