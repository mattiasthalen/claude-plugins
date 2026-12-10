# Working with code-projects

For whoever runs work through Claude Code projects with the `code-projects` plugin, and whoever maintains the plugin. It takes an *epic* from scope to merged pull requests, one thread per *stage*. The flow runs only in Claude Code projects: a *coordinator*, one thread per stage, shared project files (A9). Start with [Set up a project](#set-up-a-project), then [Deliver an epic](#deliver-an-epic). Words in italics on first use are in the [lexicon](lexicon.md).

## When to reach for it

| You have | Reach for |
|---|---|
| New work (a feature or a chore) in a Claude Code project | this flow: ask the coordinator to scope an epic |
| Research, a bug analysis or a review | a single thread, outside the flow |
| An open question in the middle of a design | a spike, which the design thread asks for |
| A project's settings or rules to add or change | a `Set up project` thread |

## Before you start

Install the plugin:

```sh
claude plugin marketplace add mattiasthalen/claude-plugins
claude plugin install code-projects@mattiasthalen
```

The install reports `(+ 3 dependencies: design, implementation, mattpocock-skills)`. Existing sdlc installs move over via the marketplace rename once `claude plugin marketplace update mattiasthalen` has run (auto-update is off, A4); the next session loads code-projects. Then remove any account-skill copies of the old stage skills (`developing-features`, `scoping-features`, `designing-features`, `planning-slices`, `building-slices`, `walking-through-changes`), so no session loads one (A10).

Each project then needs its *project settings* and *project rules*: [Set up a project](#set-up-a-project).

## Using it

### Set up a project

1. In the project, ask the coordinator for a `Set up project` thread; the thread loads `setting-up-projects`.
2. Answer its questions, one at a time: each project setting (tracker, walkthrough, design system, usage guide, narration), then any project rules. Tag each rule with a stage (scope, design, plan, build, walkthrough), `spike`, or `all`.
3. Read the block it proposes for the project instructions, under a `## Delivering epics` heading, with the pointer line first:

   ```
   Coordinator: load `code-projects:delivering-epics` when coordinating stage work
   ```

4. Say yes. The coordinator writes the block; running setup again replaces it in place.

### Deliver an epic

1. Ask the coordinator to scope an epic. It starts one thread per stage, each as the stage before reports:
   - **Scope** interviews you and drafts `scope/<epic>/epic-draft.md`; once you agree the draft, it captures the epic and its stories in the tracker.
   - **Design** runs the design interview; each branch closes only on your explicit confirmation. It saves `design/<epic>/tree.md` and the draft records.
   - **Plan** checks every *story* ships alone, merges any that can't, orders them into one PR stack and writes `plan/<epic>/brief-<i>-<story>.md` for each; you approve the plan in its thread.
   - **Build** starts for each story as soon as its base (main or the story below) exists. Each opens a draft PR on branch `<story-key>-<story-kebab>`.
   - **Walkthrough** makes a *walkthrough* of each story's PR and reports its page; the build thread links it under the PR's Evidence.
2. Watch each walkthrough and approve it in its build thread, which also asks you to share the page with the org.
3. When every walkthrough of the epic is approved, the coordinator wakes each build thread to mark its PR ready and move its ticket.
4. Run `/retro` on each thread the coordinator lists.

### Change a setting or add a project rule

Ask the coordinator for a `Set up project` thread and run setup again; it proposes the changed block and the coordinator writes it on your yes. Settings: tracker, walkthrough (voice, language, speed), design system (name, where to find it, token snapshot), usage guide (landing path, title), narration (how much build threads post). Tag each rule with a stage (scope, design, plan, build, walkthrough), `spike`, or `all`; a rule that contradicts a skill step wins.

### Use GitHub issues as the tracker

Set the tracker to GitHub issues reached with `gh`, and map the ticket types: epic = milestone, story = issue labelled `story`, task = issue labelled `task`, subtask = sub-issue. The ticket key is the issue number, so a branch reads like `95-install-from-marketplace`. Name the review, blocked and paused statuses and the columns Leave it better screens as your repository tracks them.

### Run a spike from a design

The design thread asks the coordinator for `Spike: <question>`. The spike answers that one question, reports to the design thread and resolves; the branch closes on its answer. How cheap a spike must be is a project rule tagged `spike`.

### Make a walkthrough of a story, design or PR

Ask the coordinator for one. The input is a PR's body (or a teammate's PR description and diff), a story's epic draft, or a design's tree; the video lands in that stage's folder, a teammate's PR in `walkthrough/review/`. The kit is in the plugin's `skills/making-walkthroughs/scripts/`; the walkthrough thread copies it to its scratch folder, writes `script.json`, runs `voice.py`, fills `scenes.html` with the design system's tokens, `timeline.json` and one `scene()` per scene, then renders:

```sh
mkdir -p out
python voice.py script.json out/ --voice <voice> --lang <lang> --speed <speed>
node render.js scenes.html out/
```

`voice.py` needs `pip install kokoro-onnx soundfile`, ffmpeg, and the Kokoro weights `kokoro-v1.0.onnx` and `voices-v1.0.bin` from the kokoro-onnx GitHub release in `/opt/kokoro/`; `render.js` needs Playwright with Chromium, and ffmpeg. `scenes.html` takes its colour roles (`--ink --paper --surface --accent --highlight --error --muted --mark --success --action`), `--radius`, `--margin` and fonts from the design-system setting. With the design-system setting unset, the walkthrough asks you for it; when you say the project has none, it uses the default look of the claude-artifacts `guide` tool's design topic, and asks again if that is unavailable.

### Write a usage guide for what you ship

The guide's path and title come from the usage-guide setting; set it first ([Change a setting or add a project rule](#change-a-setting-or-add-a-project-rule)). Then the stages carry it; design and build load `writing-usage-guides`:

1. The design thread writes the usage guide outline in `design/<epic>/`: the reader and what they already know, their tasks, the rules they must keep, the failures they meet, and the guide's path and title.
2. The plan names, in each brief, the guide sections that story writes.
3. Each build writes its sections from the built code, under the guide's existing headings, with real commands, file names and messages.
4. Its review has a fresh-context reader follow the guide as written and checks it against the skill's done-when list.

### Update the plugin

```sh
claude plugin update code-projects
```

## How it works

New work moves through five stages, each its own thread. The coordinator starts every thread, each as the stage before reports to it; a stage thread never starts one itself.

```mermaid
flowchart LR
  S["Scope<br/>owner agrees the epic draft"] -->|epic and stories| D["Design<br/>owner confirms each branch"]
  D -->|design tree and draft records| P["Plan<br/>owner approves the plan"]
  P -->|one brief per story| B["Build, one per story<br/>draft PR"]
  B -->|branch and draft PR| W["Walkthrough<br/>video page"]
  W -->|page link| B
  B -->|owner approves every walkthrough| R["PRs marked ready"]
  D -->|one open question| K["Spike"]
  K -->|answer| D
```

Every hand-off is a report to the coordinator, which starts or wakes the next thread; only a spike reports straight to its design thread. The plugin has eight skills, each shown as `code-projects:<skill>`:

| Skill | Thread | Does |
|---|---|---|
| `setting-up-projects` | `Set up project` | writes the project's settings and rules into its instructions |
| `delivering-epics` | the coordinator | the map: stages, roles, naming, shared rules |
| `scoping-epics` | `Scope: <epic>` | interviews you, drafts the epic and its stories, captures them in the tracker |
| `designing-epics` | `Design: <epic>` | runs the design interview, saves the design tree, drafts the records |
| `planning-epics` | `Plan: <epic>` | checks each story ships alone, orders them into one stack, briefs each |
| `building-stories` | `Build (i/n) <epic>: <story>` | tests, implementation, review, draft PR |
| `making-walkthroughs` | `Walkthrough (i/n) <epic>: <story>` | a narrated, captioned video, published as a page |
| `writing-usage-guides` | loaded by Design and Build | the usage guide's shape, conventions and done-when list |

Where each rule lives:

- The flow's map and shared rules live in the plugin (`delivering-epics`), so a plugin update reaches every project. The project's values live in its instructions, as project settings and project rules; the plugin names none ([ADR-0005](decisions/0005-projects-supply-their-own-settings-and-rules.md)).
- One story = one PR = one branch `<story-key>-<story-kebab>` (`delivering-epics`, Naming).
- Working documents live in the project's shared files (`scope/`, `design/`, `plan/`, `build/`, `walkthrough/<epic>/`) and are never committed. ADRs, the assumptions record, the lexicon and the usage guide are: each ADR, lexicon change and assumption in the first story PR that needs it, each usage-guide section with the story that ships what it describes ([ADR-0007](decisions/0007-working-documents-live-in-the-projects-shared-files.md)).
- A skill change ships when it works; file its eval task under the epic ([ADR-0006](decisions/0006-skill-lines-are-earned-after-delivery.md)). Bump `version` in `plugins/code-projects/.claude-plugin/plugin.json` on every plugin change (this repository's `CLAUDE.md`).
- A new misread or any other kit fix goes into `skills/making-walkthroughs/scripts/` in a plugin PR, with the version bump and an eval task.

See also: [assumptions](assumptions.md) A6, A9 to A11.

## When it fails

- **The coordinator doesn't load the map.** The pointer line is missing from the project instructions; run setup again (A11).
- **A stage keeps asking for a setting.** It is unset; let the stage propose it and approve the coordinator's write, or add it through setup.
- **`voice.py: error: the following arguments are required: --voice, --lang, --speed`.** The walkthrough setting is unset; the kit has no defaults. Set it.
- **Text renders in the wrong font.** A font missing from `fonts/` beside `scenes.html` silently falls back; add the design system's font files to `fonts/` and point `scenes.html`'s `@font-face` rules at them.
- **`design token --accent is unfilled in scenes.html`** (or another colour role). Fill it in `scenes.html`'s `:root` from the design-system setting.
- **`render.js` stops with `ReferenceError: seek is not defined`.** `--radius` or `--margin` is unfilled, or `scenes.html`'s `:root` is still empty as shipped; the kit stops before it can say which. Fill every token in `:root` from the design-system setting.
- **The install reports a missing dependency.** Check the marketplace is added and the upstream repository is reachable ([ADR-0008](decisions/0008-code-projects-declares-its-upstream-plugins-unpinned-and-uncopied.md), A6).
- **An old skill copy loads.** Remove the account copy (A10).

## It's working if

- The project instructions hold one `## Delivering epics` block, its pointer line first.
- Each stage thread reports to the coordinator and resolves, and the next stage's thread appears without you starting it.
- Each story has one draft PR on branch `<story-key>-<story-kebab>`, its walkthrough page the first bullet under Evidence.
- No `scope/`, `design/`, `plan/`, `build/` or `walkthrough/` file appears in a PR's diff.
- Once you approve every walkthrough of the epic, each PR is marked ready and its ticket shows the tracker setting's review status.

## Common questions

None asked yet. To ask one about code-projects, file a ticket in this project's tracker: an issue in [mattiasthalen/claude-plugins](https://github.com/mattiasthalen/claude-plugins/issues).
