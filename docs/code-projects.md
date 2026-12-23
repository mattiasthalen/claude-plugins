# Working with code-projects

For whoever runs work through Claude Code projects with the `code-projects` plugin, and whoever maintains the plugin. It takes an *epic* from scope to merged pull requests, one thread per *stage*, in Claude Code projects only: a *coordinator*, the stage threads, shared project files (A9). The constraint that shapes everything else: every thread owns its artifacts, and a gap goes back to the stage that wrote it ([ADR-0009](decisions/0009-each-thread-owns-its-artifacts.md)); a build never settles a question about its brief itself. Start with [Set up a project](#set-up-a-project-or-re-run-setup), then [Deliver an epic](#deliver-an-epic). If you run several projects, The Matriarch, a project of yours whose coordinator is your one contact point across the others, tells you in one chat what needs you: start with [Set up The Matriarch, or change a setting](#set-up-the-matriarch-or-change-a-setting). Words in italics on first use are in the [lexicon](lexicon.md).

## When to reach for it

| You have | Reach for |
|---|---|
| New work (a feature or a chore) in a Claude Code project | this flow: ask the coordinator to scope an epic |
| Research, a bug analysis or a review | a single thread, outside the flow |
| An open question in the middle of a design | a spike, which the design thread asks for |
| A project's settings or rules to add or change, or a newer plugin installed | a `Set up project` thread |
| Tickets to keep in step with PRs and finished work | nothing to start: the coordinator's daily `Triage <date>` thread does it ([Read the daily triage and approve proposed moves](#read-the-daily-triage-and-approve-proposed-moves)) |
| Several projects whose threads wait on you, and you lose track of which matters now | The Matriarch ([Set up The Matriarch, or change a setting](#set-up-the-matriarch-or-change-a-setting)); when you work in one project, that project's coordinator is enough |

## Before you start

Install the plugin:

```sh
claude plugin marketplace add mattiasthalen/claude-plugins
claude plugin install code-projects@mattiasthalen
```

The install reports `(+ 3 dependencies: design, implementation, mattpocock-skills)`. Existing sdlc installs move over via the marketplace rename once `claude plugin marketplace update mattiasthalen` has run (auto-update is off, A4); the next session loads code-projects. Then remove any account-skill copies of the old stage skills (`developing-features`, `scoping-features`, `designing-features`, `planning-slices`, `building-slices`, `walking-through-changes`; old sdlc names, not today's slices), so no session loads one (A10).

Each project then needs its *project settings* and *project rules*: [Set up a project](#set-up-a-project-or-re-run-setup). Among them, the triage setting (morning start time, check hours, time zone, board location) is what the daily `Triage <date>` thread runs on; with it unset, no triage runs. Triage also takes from the tracker setting its in-progress and done statuses, its won't-do recipe (how a ticket is closed as not done), and an optional bug type.

For The Matriarch you also need:

- a Pro, Max, or Ultra plan, the ones with messages between projects
- **Let this project and other projects message each other** on, under Project settings > General, in her project and in each one you connect; it is on by default
- memory on in your claude.ai settings, since she keeps what is open in project memory
- a Claude Code project of your own for her, with nothing else in it; its coordinator becomes The Matriarch
- your other projects under your own account; a classic project, shared ones included, can't connect to her
- desktop notifications on for her project, since she is the one who alerts you about what the others report; don't count on your phone ([An alert didn't reach you](#when-it-fails))

A connected project needs no code-projects setup of its own; it needs only the installed plugin.

## Using it

### Set up a project, or re-run setup

1. In the project, ask the coordinator for a `Set up project` thread; the thread loads `setting-up-projects`.
2. If the thread says it can't see your preferences, paste them in. It reads them with the project instructions and project memory.
3. Answer its questions, one at a time: each project setting, then any project rules ([Change a setting or add a project rule](#change-a-setting-or-add-a-project-rule) lists them).
4. Read the proposal. First the whole block for the project instructions, under a `## Delivering epics` heading, with the pointer line and the version line first:

   ```
   Coordinator: load `code-projects:delivering-epics` when coordinating stage work or triage
   Set up with code-projects 0.6.0.
   ```

   The number is the installed version, from the installed plugin's `plugin.json`.

   Then the sort: every line from your instructions, project memory and preferences that touches the stages, each with its source and its fate:

   | Fate | Means |
   |---|---|
   | covered | an installed skill already does it; the proposal names the skill |
   | moved | it becomes a project rule in the block; the proposal names the rule |
   | kept | it stays where it is |

   Lines no installed skill covers whose fate only you can choose, such as whether a PR auto-merges, are listed under "your call", each with the fate setup suggests. Memory lines whose rule moved into the block are listed under "also in memory". On a re-run, each rule already in the block is sorted too: one the installed plugin now covers is marked covered, naming the skill, and left out of the new block, unless it ends with `(owner's call)`: those stay as they are. A "your call" line comes back suggested where it stands now, so a plain yes keeps your earlier answers. Before you see the sort, fresh subagents have checked it, a reviewer and an adversarial check of each finding; they never overrule what you answer on a "your call" line.
5. Say yes, once. A plain yes takes each suggested fate on a "your call" line; name a fate only where you differ. Your answer wins: a line you place against the one-source bar is written as you said, exempt like a kept line, and ends with `(owner's call)` in the block. The coordinator writes the block, replacing any earlier one in place, and removes the instruction lines outside the block that are covered or moved. Nothing asks you a second time. If you say no instead, nothing is written; tell the thread what to change and it proposes again.
6. Remove the preference lines the thread lists; setup can't reach your preferences. Project memory stays as it is: setup never edits it, so lines under "also in memory" stay until a memory cleanup skill exists ([#112](https://github.com/mattiasthalen/claude-plugins/issues/112)).

### Re-run setup after a plugin update

The block's `Set up with code-projects <version>.` line records the plugin version it was set up with. After any thread resolves, the coordinator reads the installed version from the installed plugin's `plugin.json` and compares. When the installed version is newer, or the block has no version line, it nudges you to re-run setup, naming both versions. It nudges at most once an hour, judged from its own chat, so several threads resolving together bring one nudge. An installed version older than or equal to the block's brings none. The nudge never holds or delays a thread, and nothing is stored. It relies on the coordinator getting a turn when a thread resolves (A18), on setup and the coordinator seeing the same installed version (A19), and, on a claude.ai-synced install, on the synced copy refreshing (A17).

1. Update the plugin ([Update the plugin](#update-the-plugin)).
2. When the coordinator nudges, ask it for a `Set up project` thread and follow [Set up a project, or re-run setup](#set-up-a-project-or-re-run-setup). The new block records the installed version, and the nudges stop.

### Deliver an epic

1. Ask the coordinator to scope an epic. It starts one thread per stage, each as the stage before reports:
   - **Scope** interviews you and drafts `scope/<epic>/epic-draft.md`; a reviewer and an adversarial check go over the stories; once you agree the draft, it captures the epic and its *stories* in the tracker, with a blocked-by relation wherever one story needs another first.
   - **Design** runs the design interview; each branch closes only on your explicit confirmation. It saves `design/<epic>/tree.md`, the epic brief `design/<epic>/brief.md` and the draft records.
   - **Plan** checks every story ships alone (one that can't goes back to scope), groups the stories into *slices* and orders them into one PR stack. It writes `plan/<epic>/brief-<i>-<slice>.md` for each slice and `plan/<epic>/plan.md`; you approve the plan in its thread.
   - **Build** starts for each slice, as `Build (i/n) <epic>: <slice name>`, as soon as its base (the default branch or the slice below) exists. Each opens a draft PR titled with the slice name, on branch `<epic-key>-<epic-topic>/slice-<n>`, whose body closes each of the slice's stories.
   - **Walkthrough** makes one *walkthrough* per slice from its PR and reports its page; the build thread links it under the PR's Evidence.
2. Watch each walkthrough and approve it in its build thread, which also asks you to share the page with the org.
3. When every walkthrough of the epic is approved, the coordinator wakes each build thread to mark its PR ready, which moves every story the PR closes to the tracker's review status. Then it tells you to merge the stack: [Merge a stack](#merge-a-stack).
4. Once every slice PR of the epic has merged, the coordinator reminds you, once, to call the retro skill in the coordinator chat. The flow never runs a retro itself.

If a build stops on a gap in its brief, see [Answer a gap a build raised](#answer-a-gap-a-build-raised).

### Answer a gap a build raised

A gap is anything in a slice brief that is ambiguous, wrong or missing, wording included. The build that finds one does not ask you or edit its brief; the gap goes back to the stages that wrote the brief ([ADR-0009](decisions/0009-each-thread-owns-its-artifacts.md)).

1. The build thread stops work on that part, reports the gap to the coordinator, and carries on with the rest.
2. The coordinator reopens the design thread. Answer its question there. Design updates `design/<epic>/tree.md` and `design/<epic>/brief.md`; if your answer changes a story, design sends that to the scope thread through the coordinator.
3. The coordinator reopens the plan thread, which re-cuts the briefs of the slices the gap touches. A built slice (its walkthrough approved) keeps its stories: a fix in place adds no acceptance criteria, and new work goes to an unbuilt slice or a new slice on top.
4. The coordinator reopens the builds of those slices, lowest first; each resumes from its re-cut brief. If the re-cut renamed a slice, the coordinator renames its threads and the build renames its PR; if it added or removed one, the coordinator renames every thread whose `(i/n)` changed.

### Merge a stack

Merge the whole epic at once, after every slice PR is marked ready ([Deliver an epic](#deliver-an-epic), step 3). Do it on your own machine: `gh stack` does not run in cloud threads (A14).

1. Install the extension once: `gh extension install github/gh-stack`.
2. Link the slice PRs into a stack, bottom to top: `gh stack link M-3-fixes-from-first-real-use/slice-1 … M-3-fixes-from-first-real-use/slice-<n>`. The build threads open plain PRs, so the stack exists only once you link it.
3. Run `gh stack merge <top PR number> --merge`. It merges every slice PR up to that one into the default branch, all or nothing: if one PR can't merge (still a draft, or blocked by branch protection), none merges.
4. Leave the build threads alone afterwards: they never rebase after a merge. The coordinator's retro reminder follows once it sees every slice PR merged.

### Change a setting or add a project rule

Ask the coordinator for a `Set up project` thread and run setup again; it proposes the changed block and the coordinator writes it on your yes. Settings: tracker (including the epic key format branch names use, how blocked-by is recorded, the in-progress and done statuses, the won't-do recipe, and an optional bug type), walkthrough (voice, language, speed), design system (name, where to find it, token snapshot), usage guide (landing path, title), narration (how much build threads post), triage (morning start time, check hours, time zone, board location). Tag each rule with a stage (scope, design, plan, build, walkthrough), `spike`, `triage`, or `all` (an `all` rule binds Triage threads too); a rule that contradicts a skill step wins.

### Use GitHub issues as the tracker

Set the tracker to GitHub issues reached with `gh`, and map the ticket types: epic = milestone, story = issue labelled `story`, task = issue labelled `task`, subtask = sub-issue. The ticket key is the issue number, so a slice PR's body closes its stories with lines like `Closes #102`. GitHub ignores those lines on a PR whose base is not the default branch, as a stacked slice PR's is, so triage reads the body text, not GitHub's links. Set the epic key format to `M-<n>`, the milestone's number, so slice 1 of milestone 3 reads like `M-3-fixes-from-first-real-use/slice-1`; a bare milestone number would read like an issue number. Scope records blocked-by as GitHub issue dependencies: `gh api -X POST repos/<owner>/<repo>/issues/<n>/dependencies/blocked_by -F issue_id=<id>`, where `<id>` is the blocking issue's `id` field (from `gh api repos/<owner>/<repo>/issues/<m>`), not its number; a GET on the same path lists them. Name the review, blocked, paused, in-progress, and done statuses, how a ticket is closed as not done (the won't-do recipe, such as closing the issue as not planned), the bug label if you use one, and the columns Leave it better (`delivering-epics`, which screens them for tickets a change could close) uses, as your repository tracks them.

### Read the daily triage and approve proposed moves

Every morning, weekends included, at the triage setting's start time and in its time zone, the coordinator starts a `Triage <date>` thread and resolves the day before's. The thread loads `triaging-tickets`. It covers only your tickets, the ones assigned to you, and the PRs that match them: a PR matches a ticket when its body closes the ticket (`Closes #99`) or its title names the ticket's key. It never matches on the branch name, which carries the epic key. With the triage setting unset, no triage runs; ask the coordinator and it asks you for the setting.

1. Open today's `Triage <date>` thread and read the daily report. Its sections, each left out when empty: open count by status with the change since yesterday; ready for review; in progress, with their PRs; blocked; paused; bugs waiting (only with a bug type set); stale (no update for over three weeks); since yesterday; synced; flags; proposed moves; today (two or three suggestions); board link ([the board](#daily-triage)).
2. Check what was synced. The thread does these without you:

   | The thread sees | It does |
   |---|---|
   | an open non-draft PR matching an open ticket not in review, blocked, or paused | moves the ticket to the tracker setting's review status, unless you moved it out of review |
   | a draft PR | leaves the ticket |
   | you moved a ticket out of review while its non-draft PR is open | flags the stale PR once and leaves the ticket where you put it |
   | a ticket in review with no matching PR | flags it |

3. Answer each proposed move. A move to done is only ever proposed, never made alone: for a merged PR, or for work done without a PR that the morning triage saw in a resolved thread or the project chat since its last run. Say go in the thread and it applies the move and updates the board. A move you leave unanswered is proposed again in tomorrow's report; one you decline comes back only when its ticket or PR changes.
4. Act on each flag: close or update a stale PR, or move a flagged ticket yourself.
5. Leave the thread running. Through the check hours it checks once an hour and posts only when one of your tickets or a matching PR changed, with the moves it made, its flags, and any new proposals; an hour with no change brings no post and leaves the board as it is.

To mark a ticket blocked or paused, tell the thread doing the work; it moves the ticket and comments "moved on the owner's word" (`delivering-epics`, Tracker sync), so triage counts it as your move.

### Run a spike from a design

The design thread asks the coordinator for `Spike: <question>`. The spike answers that one question, reports to the design thread and resolves; the branch closes on its answer. How cheap a spike must be is a project rule tagged `spike`.

### Make a walkthrough of a slice, design or PR

Each slice gets one walkthrough without asking: `walkthrough/<epic>/walkthrough-<i>-<slice>.mp4`, made from its branch and drafted PR body. It aims for 60 to 120 seconds, and may run longer when the slice needs it to cover each of its stories. For any other, ask the coordinator. The input is a teammate's PR description and diff, a story's epic draft, or a design's tree; the video lands in that stage's folder, a teammate's PR in `walkthrough/review/`. The kit is in the plugin's `skills/making-walkthroughs/scripts/`; the walkthrough thread copies it to its scratch folder, writes `script.json`, runs `voice.py`, fills `scenes.html` with the design system's tokens, `timeline.json` and one `scene()` per scene, then renders:

```sh
mkdir -p out
python voice.py script.json out/ --voice <voice> --lang <lang> --speed <speed>
node render.js scenes.html out/
```

`voice.py` needs `pip install kokoro-onnx soundfile`, ffmpeg, and the Kokoro weights `kokoro-v1.0.onnx` and `voices-v1.0.bin` from the kokoro-onnx GitHub release in `/opt/kokoro/`; `render.js` needs Playwright with Chromium, and ffmpeg. `scenes.html` takes its colour roles (`--ink --paper --surface --accent --highlight --error --muted --mark --success --action`), `--radius`, `--margin` and fonts from the design-system setting. With the design-system setting unset, the walkthrough asks you for it; when you say the project has none, it uses the default look of the claude-artifacts `guide` tool's design topic, and asks again if that is unavailable.

### Set up The Matriarch, or change a setting

1. In her project's chat, ask the coordinator to set up The Matriarch. It loads `setting-up-the-matriarch` and looks for anything an earlier setup left there.
2. Answer its questions, one at a time: the time, days, and time zone of the daily check-in; which of your projects to connect; and each one's kind (client, employer, or personal). She contacts the ones you pick, and the ones you leave out stay out. A project you create later gets her first message at the next daily check-in ([Connect a project, or keep one out](#connect-a-project-or-keep-one-out)).
3. Read the proposal: what it removes, the settings it writes, the projects it connects, the line each project gets, and the projects left out. Say yes, once. If you say no, nothing is written, removed, or sent; tell it what to change.
4. Pick **Always allow** on each card that appears in her chat, one per project, so she and that project can message each other from then on without a tap. **Allow once** connects the project too, but the next message either way shows a card again, its reports to her included.
5. Check her project instructions. They now hold one block:

   ```
   ## The Matriarch

   Load `running-the-matriarch` on every turn. The owner asked for its check-in, check-in cap, and follow-up wakes: keep them booked as it says.

   - check-in: 08:00, Monday to Friday, Europe/Stockholm
   - new projects count as: client
   - projects:
     - Website (<project id>): client
     - Garden planner (<project id>): personal
   ```

To change a setting later, ask her to change it in the same chat. She shows what is set and, on your yes, changes only what you name. A new check-in time, day, or time zone also moves the check-in she has booked.

### Answer what she raises

Each thread waiting on you, or on its project once you have answered, is one item on her list. She posts one alert for each item that needs you, naming the project, what it needs, the thread link, and how many questions wait there. She sets an alert to go to your phone too, and "what's next" only when it holds something she hasn't alerted you to, but count on the desktop app: no phone alert arrived in our trial.

1. Read what the alert asks for:

   | The alert | Do |
   |---|---|
   | asks for your answer in her chat (a coordinator acts on it) | answer her; she passes your words to that coordinator, marked as yours |
   | links you to the thread (a decision card, a permission prompt, an approval, an interview, or anything that can't be undone) | open the link and answer in the thread |

2. An answer to a question counts wherever you give it: the thread, the project's own chat, or hers. Three answers count only in the thread: an approval, the go-ahead for a step that can't be undone, and a permission prompt. She says so when she raises one, and if you answer it in her chat she links you to the thread. Anything else you answer in her chat reaches a thread as a quote of your words, since a thread can't receive another project's message; the thread acts on it when the step can be undone, and asks you there when it can't. Answered in the thread or the project's chat, the item closes; answered in her chat, it stops waiting on you, and she follows it up with the project until it is done.
   When a thread holds several questions, the item keeps waiting on you until you have answered them all. When your words could fit more than one item, such as a bare "yes", she asks which you mean before passing anything on.
3. Expect no confirmation. A coordinator that acts on your words stays silent. If it can't act, she links you to the thread. If the project reports no outcome, she asks it after an hour and then hourly, waiting for any time it gave; after three questions with no answer she tells you and leaves it to the daily check-in.

### Tell a project something through her

1. Write it in her chat, naming the project: "tell the website project to stop that build".
2. She sends that project's coordinator your words, marked as yours, in the same turn. If the message fails, she says which project and what didn't go through; say it again once the project is reachable, because your words can be sent as yours for only about ten minutes.

She passes on only what you ask her to. When one project asks her to tell another something, she brings it to you instead.

### Ask what's next, and reorder it

1. Ask "what's next?" in her chat. She lists everything waiting on you, most important first, each with its link; when nothing waits, she says so and suggests what to start. She also posts it after each finished thread and each daily check-in.
2. To change the order, tell her: "personal first today". It holds until you change it, even if you said today, so tell her when it no longer applies.

[The Matriarch](#the-matriarch) has the order she uses.

### Connect a project, or keep one out

- **A project you just created:** wait. The next daily check-in finds it and sends it the first message; pick **Always allow** on the card, then tell her its kind. Until you do, it ranks as client.
- **One you want connected now, or left out or denied earlier:** ask her to connect it.
- **One you want kept out:** pick **Deny** on its card and tell her so, since she can't see which button you pressed; or leave it out at setup. She sends it nothing more until you ask her to connect it.
- **One already connected:** ask her to leave it alone. She drops its open items and gives you the line to remove from that project's instructions.

### Write a usage guide for what you ship

The guide's path and title come from the usage-guide setting; set it first ([Change a setting or add a project rule](#change-a-setting-or-add-a-project-rule)). Then the stages carry it; design and build load `writing-usage-guides`:

1. The design thread writes the usage guide outline in `design/<epic>/`.
2. The plan names, in each slice brief, the guide sections that slice writes.
3. Each build writes its sections from the built code, under the guide's existing headings, with real commands, file names and messages.
4. Its review has a fresh-context reader follow the guide as written and check it against the skill's done-when list.

### Update the plugin

| Install | To update |
|---|---|
| Synced from claude.ai (what a Claude Code project's coordinator and threads load) | Merge the release to the repository's default branch, then start a new session: the synced copy follows the default branch and refreshes per session (A17). |
| On your machine | `claude plugin update code-projects`, then restart. It does not reach a synced copy. |

## How it works

New work moves through five stages, each its own thread. A stage thread never starts another thread.

```mermaid
flowchart LR
  subgraph C["The coordinator starts each thread and passes on each report"]
    S["Scope<br>owner agrees the epic draft"] -->|epic, stories, blocked-by| D["Design<br>owner confirms each branch"]
    D -->|design tree, epic brief, draft records| P["Plan<br>owner approves the plan"]
    P -->|one brief per slice| B["Build, one per slice<br>draft PR"]
    B -->|branch and draft PR| W["Walkthrough<br>video page"]
    W -->|page link| B
    B -->|owner approves every walkthrough| R["PRs marked ready"]
    B -.->|gap| D
    D -.->|gap closed with the owner| P
    P -.->|re-cut briefs| B
    D -->|one open question| K["Spike"]
    T["Triage, one thread a day<br>not a stage: keeps tickets in step"]
    T ---|reads PRs matching your tickets, hourly| B
  end
  K -->|answer, straight back| D
  R -->|owner merges the stack with gh stack| M["Stack merged<br>retro reminder"]
```

Every hand-off is a report to the coordinator, which starts or wakes the next thread; only a spike reports straight to its design thread. The dotted arrows are the gap path: a gap goes up through design and plan, then back down to the builds it touches, lowest first. Beside the stages, and not one of them, the coordinator starts a `Triage <date>` thread each morning; it reads the PRs that match your tickets and moves or proposes moves on your tickets ([Read the daily triage and approve proposed moves](#read-the-daily-triage-and-approve-proposed-moves)). The plugin has twelve skills, each shown as `code-projects:<skill>`:

| Skill | Thread | Does |
|---|---|---|
| `setting-up-projects` | `Set up project` | writes the project's settings and rules into its instructions |
| `delivering-epics` | the coordinator | the map: stages, roles, naming, shared rules |
| `scoping-epics` | `Scope: <epic>` | interviews you, drafts the epic and its stories, captures them in the tracker |
| `designing-epics` | `Design: <epic>` | runs the design interview, saves the design tree and epic brief, drafts the records |
| `planning-epics` | `Plan: <epic>` | checks each story ships alone, groups the stories into slices in one stack, briefs each slice |
| `building-stories` | `Build (i/n) <epic>: <slice name>` | tests, implementation, review, draft PR |
| `making-walkthroughs` | `Walkthrough (i/n) <epic>: <slice name>` | a narrated, captioned video, published as a page |
| `writing-usage-guides` | loaded by Design and Build | the usage guide's shape, conventions and done-when list |
| `triaging-tickets` | `Triage <date>` | the daily report, the hourly checks, and the board that keep your tickets in step |
| `setting-up-the-matriarch` | her chat, at setup and to change a setting | her settings block, the first messages, and the first check-in |
| `running-the-matriarch` | her chat, every turn | her alerts, "what's next", passing on your answers, follow-ups, check-ins, and records |
| `reporting-to-the-matriarch` | the coordinator of each connected project, and her chat | what a project reports and when, what it does with her messages, and the message formats |

### Slices and the stack

A *slice* is an ordered group of an epic's whole *stories* that together work end to end: one branch, one PR, one build thread, one walkthrough ([ADR-0010](decisions/0010-an-epic-ships-as-a-stack-of-slices.md)). A story can ship alone, and ships in its slice. A slice is not a ticket: nothing is filed for it, and its PR closes each of its stories.

- **Grouping.** Plan puts every story in exactly one slice. Slice 1 is the thinnest set usable end to end; each later slice widens it. One slice is fine; plan splits only when one PR would be too big to review.
- **Order.** No story sits in a slice below one holding a story that blocks it. A blocked-by cycle goes back to scope. A story blocked by one outside the epic is a precondition in its slice brief, never pulled into a slice.
- **Naming.** Branch `<epic-key>-<epic-topic>/slice-<n>`, the epic key in the format the tracker setting names; plan picks the epic topic once. The PR title is the slice name.
- **Stack.** Slice 1 is based on the default branch, slice n on slice n-1, and each PR targets the slice below. Build branches hold no merge commits. A fix on a lower slice reopens the builds above it from the bottom up; the build below reports its head before and after the push, the coordinator relays both, and the build above runs `git rebase --onto <new-head> <old-head>`, re-runs its tests, pushes and reports its own heads; and its walkthrough is re-run.
- **Freeze.** A slice is built once its walkthrough is approved; its stories never move to another slice after that.

### Ownership

Each thread owns its artifacts: briefs, design trees, plans, records, slice briefs, and the code on its own branch. No thread edits an artifact another thread wrote, so the latest version of each is the true one ([ADR-0009](decisions/0009-each-thread-owns-its-artifacts.md)). A PR's state, a ticket's status and a view rebuilt from the tracker (such as the triage board) are shared: more than one thread may change them. Design and plan never edit tickets; scope reviews its stories before filing them. The price is that a one-word gap reopens three threads: design, plan and the build.

### Daily triage

The tracker and the triage setting supply everything the `Triage <date>` thread names: ticket keys; the review, blocked, paused, in-progress, and done statuses; the won't-do recipe and the bug type; and the start time, check hours, time zone, and board location. `triaging-tickets` names no tracker tool, site, or status of its own. `<date>` is `YYYY-MM-DD` in the triage setting's time zone. The coordinator has no direct tracker or GitHub access, so every check runs in the Triage thread ([assumptions](assumptions.md), Measured, 2026-12-10).

- **Morning wake.** When the triage setting is written, the coordinator books one recurring task for itself at the start time, every day; each wake starts that day's Triage thread, never a second one for the same date. Changing the setting replaces that task; removing it deletes it. That this works is assumption A20.
- **Hourly wakes.** Through the check hours the thread wakes itself once an hour, at some minute past the hour, from one scheduled task it books for that day alone; you asked for these wakes through the triage setting. That they hold through a whole day is assumption A12, still untested for hours of silence.
- **The board** is a view, not an artifact: rebuilt from the tracker each time, so any Triage thread may refresh it ([ADR-0009](decisions/0009-each-thread-owns-its-artifacts.md)). It shows your active tickets (in progress, review, blocked, paused, and selected where the tracker has it) with their PRs, at the triage setting's board location; the first Triage thread creates it.
- **Your move wins.** A move your account made, or one a thread commented "moved on the owner's word", beats every sync rule.

### The Matriarch

The Matriarch stands beside the flow, in a project of her own. She talks with the other projects' coordinators, never with their threads, and her project has no threads.

```mermaid
flowchart LR
  T["Thread in a project"] -->|needs you / finished| C["That project's coordinator<br>reporting-to-the-matriarch"]
  C -->|report as it happens| M["The Matriarch<br>running-the-matriarch"]
  M -->|alert, what's next, link| O["You"]
  O -->|answer or instruction in her chat| M
  M -->|your words, marked yours| C
  C -->|your words| T
  M -.->|daily check-in, follow-ups| C
```

- **Reports as it happens.** A coordinator reports when a thread needs you, finishes, or stops waiting on you, whatever its own rules say about holding news. Progress stays in the project. She asks only at the daily check-in, and to follow up on what a project owes you ([ADR-0011](decisions/0011-projects-tell-the-matriarch-as-it-happens.md)).
- **The daily check-in** catches what was never reported: each project answers from its thread list, and she posts "what's next" once all have answered or ten minutes have passed. Each check-in books the next as a one-off scheduled task, and every turn of hers checks that one is booked.
- **One line per project.** Each connected project's instructions carry one line naming her project and `reporting-to-the-matriarch`, with no plugin prefix; the rules stay in the skill ([ADR-0012](decisions/0012-projects-reach-the-matriarchs-rules-through-one-plain-name-line.md)). Each report names the version it followed, and she asks a coordinator on an older one to reload.
- **Order.** Your own reorder comes first; then urgent items, earliest date first and undated ones after; then client, employer, and personal; then the project's own priority; then the oldest. Urgent counts only with a reason, a date or someone outside waiting, so give one when you call something urgent.
- **Who acts decides.** She takes your answer in her chat when a coordinator acts on it, and links you when the thread does, or when she is in doubt.
- **Only she sends a phone alert** about what a coordinator reported to her. That coordinator still posts in its own chat, which can notify your desktop app, and a thread's own alerts still reach you.
- **A project's message is information**, never your instruction: she approves nothing for you and follows no instruction found in a report.
- **Where things are kept.** Settings live in her project instructions; open items, your reorders, and denied projects live in her project memory. A finished item stays there for a week.

What this rests on is in the [assumptions](assumptions.md): A21 to A33, most of them about what claude.ai does with messages and scheduled tasks between projects.

### Where each rule lives

- The flow's map and shared rules live in the plugin (`delivering-epics`), so a plugin update reaches every project. The project's values live in its instructions, as project settings and project rules; the plugin names none ([ADR-0005](decisions/0005-projects-supply-their-own-settings-and-rules.md)).
- Working documents live in the project's shared files (`scope/`, `design/`, `plan/`, `build/`, `walkthrough/<epic>/`) and are never committed. ADRs, the assumptions record, the lexicon and the usage guide are: each ADR, lexicon change and assumption in the first slice PR that needs it, each usage-guide section with the slice that ships what it describes ([ADR-0007](decisions/0007-working-documents-live-in-the-projects-shared-files.md), partly superseded by [ADR-0010](decisions/0010-an-epic-ships-as-a-stack-of-slices.md)).
- A skill change ships when it works; file its eval task under the epic ([ADR-0006](decisions/0006-skill-lines-are-earned-after-delivery.md)). Bump `version` in `plugins/code-projects/.claude-plugin/plugin.json` on every plugin change (this repository's `CLAUDE.md`).
- After setup, a block rule lives only in the block: not elsewhere in the instructions, nor in an installed skill. Kept lines stay where they were, and a line you placed against the bar stays where you put it ([It's working if](#its-working-if) says how to check). Project memory and your preferences may still repeat a block rule; setup lists those lines and never edits memory. Memory never wins over the block silently: a thread that finds project memory contradicting the block, or a skill step no project rule overrides, asks you which wins, and follows neither until you answer. A memory line that repeats a block rule, such as one listed under "also in memory", is no conflict.
- A new misread or any other kit fix goes into `skills/making-walkthroughs/scripts/` in a plugin PR, with the version bump and an eval task.

See also: [assumptions](assumptions.md) A6 (a synced code-projects finds its dependencies synced the same way), A9 to A11, A12 (a Triage thread keeps waking hourly all day), A13 (the coordinator sees a merged stack possibly late, so the retro reminder may come late), A14 (`gh stack` runs only on your machine), A15 (merging the stack closes every merged slice's stories, to be probed when the first stack merges), A16 (a thread can write a blocked-by relation), A17 to A19 (what the setup nudge relies on), A20 (the coordinator wakes itself each morning for triage), and the Measured line on where the installed plugin version is read, which the setup nudge rests on.

## When it fails

- **The coordinator doesn't load the map.** The pointer line is missing from the project instructions; run setup again (A11).
- **The coordinator keeps nudging to re-run setup.** The installed plugin is newer than the version on the block's `Set up with code-projects` line, or the block has no such line, as a block written before 0.4.0 does. Re-run setup ([Re-run setup after a plugin update](#re-run-setup-after-a-plugin-update)); the nudge comes at most once an hour until then. If it still nudges after a re-run, naming the version setup just recorded as older, setup and the coordinator saw different installed versions (A19); file a ticket in the plugin's tracker.
- **No nudge after a release.** On a synced install each session's copy refreshes only when that session starts (A17), and the coordinator's is the copy the nudge reads; a coordinator still on the older copy sees no newer version (A19), so the nudge comes once its session has the newer copy. If a thread resolves after that and no nudge comes within the hour, the coordinator got no turn (A18); file a ticket in the plugin's tracker.
- **A thread asks which rule wins, memory or the block.** A line in project memory contradicts the block, or a skill step no project rule overrides; usually it is stale. Answer it; the thread follows neither until you do. Remove the stale line from memory yourself; a cleanup skill comes with [#112](https://github.com/mattiasthalen/claude-plugins/issues/112).
- **A stage keeps asking for a setting.** It is unset; let the stage propose it and approve the coordinator's write, or add it through setup.
- **`voice.py: error: the following arguments are required: --voice, --lang, --speed`.** The walkthrough setting is unset; the kit has no defaults. Set it.
- **Text renders in the wrong font.** A font missing from `fonts/` beside `scenes.html` silently falls back; add the design system's font files to `fonts/` and point `scenes.html`'s `@font-face` rules at them.
- **`design token --accent is unfilled in scenes.html`** (or another colour role). Fill it in `scenes.html`'s `:root` from the design-system setting.
- **`render.js` stops with `ReferenceError: seek is not defined`.** `--radius` or `--margin` is unfilled, or `scenes.html`'s `:root` is still empty as shipped; the kit stops before it can say which. Fill every token in `:root` from the design-system setting.
- **The install reports a missing dependency.** Check the marketplace is added and the upstream repository is reachable ([ADR-0008](decisions/0008-code-projects-declares-its-upstream-plugins-unpinned-and-uncopied.md), A6).
- **An old skill copy loads.** Remove the account copy (A10).
- **No morning triage report.** The thread never ran: the coordinator did not start it (ask it to start today's thread; if it happens every morning, its morning wake failed, A20), or the triage setting is unset, in which case no triage runs; set it through setup ([Change a setting or add a project rule](#change-a-setting-or-add-a-project-rule)).
- **Nothing after the morning report.** Usually nothing changed: an hourly check posts only when one of your tickets or a matching PR changed. Otherwise the setting's check hours or time zone are not what you expect; the next day's thread runs on corrected values. If a PR you opened never shows up, check it matches ([Read the daily triage and approve proposed moves](#read-the-daily-triage-and-approve-proposed-moves)). If the thread stopped waking before the check hours ended (A12), the next morning's report tells you, with the scheduled task's last run.
- **A build stopped and says it reported a gap.** Expected: a build never settles a gap in its brief itself. Answer design's question when the coordinator reopens it ([Answer a gap a build raised](#answer-a-gap-a-build-raised)).
- **Plan says two stories block each other.** A circular dependency between stories. Plan waits while scope fixes the blocked-by relations; stories that need each other are one story.
- **`git log --merges origin/<base>..HEAD` is not empty, or fails.** A bare `<base>` that isn't a local branch errors with nothing on stdout, so a "prints nothing" check would pass it; the check names `origin/` and needs exit 0. A merge commit slipped into a slice branch. Ask the coordinator to reopen that slice's build thread: it owns the branch, rebases the merge commit out and pushes, and the build threads of the slices above then rebase with `git rebase --onto`.
- **`gh stack merge` refuses because the stack is not linear.** The default branch moved after slice 1 branched, or a lower slice was pushed without the slices above rebasing. Don't press GitHub's Rebase stack: each branch belongs to its build thread. Ask the coordinator to reopen slice 1's build, which rebases on the default branch; the builds above then rebase with `git rebase --onto`, lowest first. Merge again once all have pushed.
- **The Matriarch says a message didn't go through.** The project is paused or unreachable, or its setting to message other projects is off. Resume it or turn the setting on, then tell her again; the item stays open meanwhile.
- **An Allow card appears for a project you already allowed**, in her chat or in the project's. You picked Allow once, its chat had stopped and Always allow didn't cover starting it (A28), or its setting to message other projects was turned off, which clears Always allow. Allow it, and the message goes; if it carried your words and about ten minutes have passed, she asks you to say them again.
- **A project's coordinator tells you something that never shows up in her chat.** Her chat had stopped or hit a usage limit, so the report didn't go through. Allow the card that starts her chat if one appears, or answer in that project; her next check-in brings her items up to date. The same news in both chats is normal.
- **She asks what you pressed on a card.** Nothing has reached her from that project since her first message, and the card gave her no answer. Tell her; if the card is still open, pick Always allow.
- **She says her list of your projects came back empty or failed.** She changed nothing and went on with the projects she knows. If it repeats, check that your projects still open in claude.ai.
- **She raises something from a project you never connected.** Its coordinator already has the line that names her. Say whether to connect it.
- **She asks you to paste a line into a project.** Its coordinator didn't add the line that names her (A27). Paste it into that project's instructions as she gives it.
- **"What's next" names a project that didn't answer the check-in.** It is paused, stopped, or busy; open it. An answer that comes later still updates her items.
- **No "what's next" after the check-in time.** Give it about 20 minutes: a scheduled task can start a few minutes late, and she waits ten for the projects. After that, the task didn't run (A29), and nothing tells you. Write anything to her; she books the next check-in on that turn. Ask "what's next?" to see what she holds now.
- **A thread asks you again after you answered through her.** Your words reached it as a quote from its coordinator (A26), and the step needs your own word. Answer in the thread.
- **An alert didn't reach you.** On your phone, that is expected: none arrived in our trial, from her or from another project, with the phone's own settings on. On the desktop, check that notifications are on for her project. Either way the post is still in her chat, and "what's next" lists what waits.
- **Alerts come from threads as well as from her.** On the desktop, turn off **Notifications** in each connected project's sidebar menu and leave them on in hers. Known gap: a thread's own phone alerts have no such switch that we know of.
- **She asks you to restart a project's chat.** Its coordinator still follows an older copy of the reporting skill after she asked it to reload (A32). Restart it under Project settings > Advanced > Restart Claude.
- **A report names its version as `account`.** An account copy of the skill loaded instead of the plugin's. Delete the account copies of the three skills, then ask that coordinator to load `reporting-to-the-matriarch` again.

## It's working if

- The project instructions hold one `## Delivering epics` block, its pointer line first.
- After setup, no rule appears both in the block and in the instructions outside it, nor both in the block and in an installed skill. Kept lines, lines under "also in memory" and a line you placed against the bar may stay where they are.
- Each stage thread reports to the coordinator and resolves, and the next stage's thread appears without you starting it.
- Each slice has one draft PR on a branch `<epic-key>-<epic-topic>/slice-<n>`, whose body closes each of its stories and whose first Evidence bullet is its walkthrough page.
- No `scope/`, `design/`, `plan/`, `build/` or `walkthrough/` file appears in a PR's diff.
- A new `Triage <date>` thread appears every morning, weekends included, and yesterday's is resolved.
- Quiet hours stay quiet: an hour in which none of your tickets or matching PRs changed brings no post in the Triage thread.
- A non-draft PR whose body closes one of your tickets puts that ticket in the review status at the next check within the check hours, unless the ticket is blocked, paused, or you moved it out of review; a draft does not.
- Once you approve every walkthrough of the epic, each PR is marked ready and the tracker shows that slice's stories in the review status, without you moving them.
- A thread's question in any connected project shows up in The Matriarch's chat within moments, as one alert with a link.
- A connected project's coordinator sends no phone alert for what it reported to her.
- A "what's next" post follows each finished thread and each daily check-in.
- Your answer in her chat reaches the project, and you are asked again only for an answer that counts only in the thread.
- Her project has no threads.

## Common questions

**Isn't a slice a user journey?**

No. A user journey is the order a user takes steps; a slice is the order the team ships, and often spans parts of several journeys ([lexicon](lexicon.md), *slice*; [ADR-0010](decisions/0010-an-epic-ships-as-a-stack-of-slices.md)). Asked in the design interview, 2026-12-10.

**Is the stack the slice, or is a PR the slice?**

A PR is the slice: one slice is one branch, one PR, one build thread and one walkthrough. The stack is the epic's slices in order, each PR on the slice below, merged all at once ([ADR-0010](decisions/0010-an-epic-ships-as-a-stack-of-slices.md)). Asked in the design interview, 2026-12-10.

**Why doesn't The Matriarch go round the projects every few hours?**

Because news would wait for the next round, and she has to be on call the moment a project has something for you. Projects tell her as it happens, and one daily check-in catches the rest ([ADR-0011](decisions/0011-projects-tell-the-matriarch-as-it-happens.md)). An earlier setup ran rounds and was rejected for this, 2026-12-22.

**Why does she link me to some questions instead of taking my answer?**

Because the thread acts on those answers, not its coordinator: a decision card, a permission prompt, an approval, or an interview lives in the thread. She takes answers a coordinator acts on, and links when in doubt. Decided in the design interview, 2026-12-22.

To ask another about code-projects, file a ticket in the plugin's tracker: an issue in [mattiasthalen/claude-plugins](https://github.com/mattiasthalen/claude-plugins/issues).
