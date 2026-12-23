# Assumptions

What this marketplace's designs rest on without having verified, each with how you would know it stopped holding, plus measured facts that would cost time to rediscover.

## Standing

| Id | Assumption | Area | Stops holding when |
|----|------------|------|--------------------|
| A3 | Nobody but Mattias installs from this marketplace, so a breaking release breaks no one else. | marketplace | Someone reports an install of a plugin from `mattiasthalen`. |
| A4 | Upstream plugins release by bumping `version` in their `plugin.json`, and Mattias runs `claude plugin update` to pick a release up (auto-update is off for this marketplace). `design` also needs a `design--v<version>` tag, since `implementation`'s `design >=0.7.0` makes updates resolve at the highest matching tag (ADR-0008). Evals run upstream's default-branch head. | marketplace / upstream | The versions `evals/fetch-deps.sh` prints differ from `claude plugin list` (ignoring the `-<commit>` suffix a tag-resolved install shows), an upstream drops `version`, or `implementation` drops or changes its range on `design`. |
| A6 | `code-projects` turned on from claude.ai finds its bare-name `dependencies` met by design, implementation and mattpocock-skills synced the same way. | code-projects / claude.ai | `claude plugin list` in a cloud session shows `code-projects@synced` disabled for an unmet dependency. |
| A9 | The flow runs only in Claude Code projects: a coordinator, one thread per stage, shared project files. | code-projects | The owner needs a stage to run outside a Claude Code project. |
| A10 | Until the owner removes the account-skill copies (right after install), a session may load an old copy, chiefly the coordinator loading the old map. New names differ from the old, so stage skills rarely collide. | code-projects / claude.ai | A session loads an account copy after removal. |
| A11 | The coordinator follows project instructions as standing rules, so it loads `code-projects:delivering-epics` from the pointer line. | code-projects / claude.ai | A coordinator starts stage work without loading the map while the pointer is in instructions. |
| A12 | A project thread woken hourly by a recurring scheduled task bound to it keeps waking through a whole day, including hours with nothing posted (spike 2026-12-10: 12 of 12 one-shot wakes arrived through the same scheduler in about 70 minutes with nothing posted; the self check-in warning stayed non-blocking through 11 wakes; the hourly task was created but not seen firing, so its wake delivery is unobserved; hours-long silence and container reclaim untested). | code-projects / triage | A Triage thread stops waking before the day's check hours end. |
| A13 | The coordinator sees each thread's pull requests and their state in its thread list, possibly late, so it can tell when an epic's stack has merged. | code-projects / coordinator | The coordinator's thread list stops showing pull requests, or a merged stack never triggers the retro reminder. |
| A14 | `gh stack` does not run in cloud threads, so threads sync a stack with `git rebase --onto`; the owner merges with `gh stack` on his machine. | code-projects / build | `gh stack` runs in a cloud thread. |
| A15 | Merging the stack with `gh stack` closes the stories each merged slice PR's body names, although GitHub documents closing keywords only for PRs to the default branch (#104 closing #98 suggests yes). Probed when M-3's stack merges. | code-projects / tracker | A merged slice's stories stay open. |
| A16 | A cloud thread can write a blocked-by relation (`POST issues/{n}/dependencies/blocked_by`); only the read is measured. | code-projects / scope | Scope's first write is refused. |
| A17 | The claude.ai-synced code-projects copy follows the default branch and refreshes per session (likely by the account marketplace's automatic sync, which is documented only for org sync); `claude plugin update` on his machine does not reach it. | code-projects / claude.ai | A thread shows a version that differs from the default branch's plugin.json. |
| A18 | The coordinator gets a turn when a thread resolves, with the map loaded. | code-projects / coordinator | A thread resolves with a newer plugin installed and no nudge follows within the hour. |
| A19 | A setup thread and the coordinator see the same installed version. Threads get a fresh copy at start, so a stale coordinator is the likely failure, and it fails silent. | code-projects / claude.ai | A thread shows an installed version newer than the block's and no nudge follows its resolve within the hour (or setup records a version the coordinator reports as older). |
| A20 | The coordinator can create a recurring scheduled task for itself, so it wakes each morning to start the day's Triage thread (the spike probed a thread, not the coordinator). | code-projects / triage | No Triage thread appears on a morning with the triage setting set. |
| A21 | A connected project's coordinator reports to The Matriarch whenever a thread needs the owner or finishes; only its instructions make it, and nothing checks but the daily check-in. | code-projects / matriarch | A check-in finds a thread waiting on the owner that was never reported. |
| A22 | A message from another project gives the receiving coordinator a turn within moments (seen twice, 2026-12-22; not documented). | code-projects / claude.ai | A report sits unhandled in The Matriarch's chat. |
| A23 | The owner is notified when The Matriarch posts: the desktop app notifies by default, except while he views her project. | code-projects / claude.ai | An alert doesn't reach his desktop. |
| A24 | A report's urgency reason, its project's kind, and the project's own priority are enough to rank items across projects. | code-projects / matriarch | The owner reorders her often for the same reason. |
| A25 | A coordinator acts on the owner's words when The Matriarch sends them as his request with his message attached; his words are copied as his only within about 10 minutes of his writing them. | code-projects / claude.ai | A relayed answer is ignored, or the coordinator asks him again. |
| A26 | A thread acts on the owner's words when its coordinator hands them on as a quote from The Matriarch, for a step that can be undone; an approval or a step that can't be undone waits for his own word in the thread. | code-projects / claude.ai | A thread ignores a quoted answer to a step that can be undone, or acts on a quote as his approval. |
| A27 | A coordinator adds the pointer line to its instructions when The Matriarch's first message asks, seen and allowed by the owner on the Allow card, which can't carry his words. | code-projects / matriarch | A coordinator leaves the line out after first contact. |
| A28 | An active project's chat keeps running, and Always allow also lets a message start a stopped chat, so a check-in needs no tap from the owner. | code-projects / claude.ai | A send to a connected project fails with "chat isn't running" or shows an Allow card. |
| A29 | A one-off wake starts The Matriarch's chat if it has stopped. | code-projects / claude.ai | A check-in wake doesn't run. |
| A30 | A plain skill name in a project's instructions finds the plugin's prefixed skill. | code-projects / claude.ai | A coordinator can't load `reporting-to-the-matriarch` by its plain name. |
| A31 | A running coordinator follows a line added to its project instructions from its next turn, without a restart. | code-projects / claude.ai | A coordinator that added the pointer line doesn't report until its chat restarts. |
| A32 | Loading a skill again in a running chat reads the skill's current text. | code-projects / claude.ai | A report sent after a reload still names the old rules version. |
| A33 | A thread waiting on the owner is not resolved by the platform's one-week inactivity rule, or is resolved in a way its coordinator can tell apart from finished work. | code-projects / claude.ai | A thread that waited on him shows as finished with nothing he did. |

## Measured

- 2026-11-10, CLI 2.1.322, read from the bundle: a `regex` grader compiles as `new RegExp(pattern, flags)` with `flags` defaulting to empty, and a `tool_used` grader's `input_match` compiles with no flags. Neither uses `u`; patterns are still checked under `u`, which accepts a subset of what the runner accepts.
- 2026-11-10, CLI 2.1.322, read from the bundle: a `tool_used` grader's `input_match` is tested against `JSON.stringify(input)`, compact. A `regex` grader on `trace` is tested against `trace.map(JSON.stringify).join("\n")`, one whole stream-json event per line, so a pattern anchored with `^`, `$` or the `m` flag sees the event, not a bare `tool_use` block.
- 2026-11-10, CLI 2.1.322: `claude plugin install sdlc@mattiasthalen` in a fresh config installs sdlc plus its three dependencies, and `claude plugin validate` alone does not fetch upstream sources (a wrong upstream `path` passes validate and fails install).
- 2026-12-09, CLI 2.1.322 and 2.1.340: `validate --strict` accepts a top-level `renames` and fails one whose target has no entry. With `renames: {"sdlc": "code-projects"}`, an installed sdlc stays enabled through new sessions until `claude plugin marketplace update` runs; the next CLI read then enables code-projects in its place, and its dependencies stay installed.
- 2026-12-09, code-projects 0.1.0 synced from claude.ai: the installed version is readable at `~/.claude/plugins/synced/<id>/code-projects/.claude-plugin/plugin.json` from the coordinator, and from `claude plugin list` in a thread.
- 2026-12-09, `gh api repos/mattiasthalen/claude-plugins/issues/107/dependencies/blocked_by` returns `[]`: GitHub issue dependencies are reachable with `gh api`.
- 2026-12-10: cloud threads have no GitHub GraphQL; a PR is marked ready with the REST `pulls/{n}/ccr/ready_for_review` route, not `gh pr ready`.
- 2026-12-10, CLI 2.1.341: a thread reads the synced `plugin.json` directly; the coordinator's chat carries `created_at` on its messages, enough for the once-an-hour check.
- 2026-12-10: the coordinator has no direct tracker or GitHub access; checks against either run in a thread.
- 2026-12-10, hourly-wake spike: 12 of 12 self-scheduled wakes arrived over about 70 minutes with nothing posted; one hour is the minimum interval for a recurring task; the scheduler shows only a task's last run.
- 2026-12-22, the coordinator's own tool list: a project chat can book one-off wakes to the minute, by delay or by clock time with a time zone, and list and cancel its own; it has no tool to book a repeating task, and it can delete only a wake it booked itself.
- 2026-12-22, the coordinator's tests and the claude-projects docs: the project lookup lists only the owner's own projects, archived ones dropped; the first message between two projects shows an Allow card that holds at most 2,000 characters; the docs say Deny "doesn't send the message".
- 2026-12-23, the trial: a first message to another project goes only through `ask_to_message_session` (`send_message` refuses it), and its card has no field for the owner's messages, so his Allow is the approval.
- 2026-12-23, the trial: the Allow card's result tells the sending chat that the owner allowed the message, but not whether he chose Allow once or Always allow.
- 2026-12-23, the trial: `message_thread` refuses a message from another project, so a coordinator can't pass on the owner's words that The Matriarch relayed as his; the thread gets only the coordinator's quote and won't take it as his approval.
- 2026-12-23, the trial: no project post reached the owner's iPhone with the post's phone alert on and the phone's notification settings on, from The Matriarch or from another project; the cause is unknown, and the docs promise notifications only in the desktop app.
- 2026-12-23, the trial: a tap on a decision card reaches the coordinator without a message id; a wake booked with `own_followup` returns a suggestion to cancel it unless the owner or the instructions asked for it.

From the ship-flow eval spike, Claude Code on Linux cloud, `claude-opus-5-5`, 2026-11-10:

- `claude plugin eval` starts every run bare: no user settings, CLAUDE.md, memory, hooks or other plugins. Candidate preferences go in through `append_system_prompt`.
- AskUserQuestion is never offered in eval runs, even when listed in `allowed_tools`.
- The Artifact tool is off in eval runs, and `$TMPDIR` and home are read-only, so the proof can only be graded as shown inline.
- The git directory is read-only in the eval sandbox wherever it lives, so a case ends at its first commit attempt.
- Evals need `bubblewrap` and `socat` installed, or every case granting Bash refuses to start.
- Built-in skills (`code-review`, `simplify`, `dataviz`, `deep-research`) still load in eval runs.
- A `not_contains` grader passes vacuously on a run that errored; read `error` before trusting a score.
- Flow wording that says "when the requester says the change is small" was read as permission to ask; first-person wording with "size is my call" fixed it (kickoff 6/6).
- With all of `mattpocock-skills` loaded, no Pocock skill was called two branches into a design interview (`flow-mid-interview`, 4 of 4 runs across the red and head passes), so `sdlc` ships no hook denying them.
- A preservation criterion (`list` unchanged) cannot start red; at tests first the agent flags it to the requester instead of committing (`flow-tests-first`).
