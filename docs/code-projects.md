# Working with code-projects

For whoever runs work through Claude Code projects with the `code-projects` plugin, and whoever maintains the plugin. The flow runs only in Claude Code projects: a *coordinator*, one thread per stage, shared project files (A9). Words in italics on first use are in the [lexicon](lexicon.md).

The plugin has seven skills, each shown as `code-projects:<skill>`:

| Skill | Thread | Does |
|---|---|---|
| `setting-up-projects` | `Set up project` | writes the project's settings and rules into its instructions |
| `delivering-epics` | the coordinator | the map: stages, roles, naming, shared rules |
| `scoping-epics` | `Scope: <epic>` | interviews you, drafts the epic and its stories, captures them in the tracker |
| `designing-epics` | `Design: <epic>` | runs the design interview, saves the design tree, drafts the records |
| `planning-epics` | `Plan: <epic>` | checks each story ships alone, orders them into one stack, briefs each |
| `building-stories` | `Build (i/n) <epic>: <story>` | tests, implementation, review, draft PR |
| `making-walkthroughs` | `Walkthrough (i/n) <epic>: <story>` | a narrated, captioned video, published as a page |

## Tutorial: your first epic

1. Install the plugin:

   ```sh
   claude plugin marketplace add mattiasthalen/claude-plugins
   claude plugin install code-projects@mattiasthalen
   ```

   The install reports `(+ 3 dependencies: design, implementation, mattpocock-skills)`. Existing sdlc installs move over via the marketplace rename once `claude plugin marketplace update mattiasthalen` has run (auto-update is off, A4); the next session loads code-projects. Then remove any account-skill copies of the old stage skills (`developing-features`, `scoping-features`, `designing-features`, `planning-slices`, `building-slices`, `walking-through-changes`), so no session loads one (A10).

2. In the project, ask the coordinator for a `Set up project` thread; the thread loads `setting-up-projects`. Answer its questions for each *project setting* and any *project rules*, one at a time. It proposes one block for the project instructions, under a `## Delivering epics` heading, with the pointer line first:

   ```
   Coordinator: load `code-projects:delivering-epics` when coordinating stage work
   ```

   On your yes, the coordinator writes the block. Running setup again replaces the block in place.

3. Ask the coordinator to scope an *epic*. It starts one thread per *stage*:
   - **Scope** interviews you and drafts `scope/<epic>/epic-draft.md`, then captures the epic and its stories in the tracker.
   - **Design** runs the design interview; each branch closes only on your explicit confirmation. It saves `design/<epic>/tree.md` and the draft records.
   - **Plan** checks every *story* ships alone, merges any that can't, orders them into one PR stack and writes `plan/<epic>/brief-<i>-<story>.md` for each.
   - **Build** starts for each story as soon as its base (main or the story below) exists. Each opens a draft PR on branch `<story-key>-<story-kebab>`.
   - **Walkthrough** makes a *walkthrough* of each story's PR and reports its page; the build thread links it under the PR's Evidence.

4. Watch each walkthrough and approve it in its build thread, which also asks you to share the page with the org. When every walkthrough of the epic is approved, the coordinator wakes each build thread to mark its PR ready and move its ticket. Then run `/retro` on each thread the coordinator lists.

## How-to

### Change a setting or add a project rule

Ask the coordinator for a `Set up project` thread, or tell the coordinator the change directly; it writes the instructions on your yes. Settings: tracker, walkthrough (voice, language, speed), design system (name, where to find it, token snapshot), usage guide (landing path, title), narration (how much build threads post). Tag each rule with a stage (scope, design, plan, build, walkthrough), `spike`, or `all`; a rule that contradicts a skill step wins.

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

`voice.py` needs `pip install kokoro-onnx soundfile`, ffmpeg, and the Kokoro weights `kokoro-v1.0.onnx` and `voices-v1.0.bin` in `/opt/kokoro/`; `render.js` needs Playwright with Chromium, and ffmpeg. `scenes.html` takes its colour roles (`--ink --paper --surface --accent --highlight --error --muted --mark --success --action`), `--radius`, `--margin` and fonts from the design-system setting. With no design system the walkthrough uses the default look of the claude-artifacts `guide` design topic.

### Update the plugin

```sh
claude plugin update code-projects
```

## Rules to keep

- No employer or project values in the plugin: each is a project setting or a project rule ([ADR-0005](decisions/0005-projects-supply-their-own-settings-and-rules.md)).
- One story = one PR = one branch `<story-key>-<story-kebab>`.
- Working documents live in the project's shared files (`scope/`, `design/`, `plan/`, `build/`, `walkthrough/<epic>/`) and are never committed. ADRs, the assumptions record, the lexicon and the usage guide are: each ADR, lexicon change and assumption in the first story PR that needs it, each usage-guide section with the story that ships what it describes ([ADR-0007](decisions/0007-working-documents-live-in-the-projects-shared-files.md)).
- A skill change ships when it works; file its eval task under the epic ([ADR-0006](decisions/0006-skill-lines-are-earned-after-delivery.md)). Bump `version` in `plugins/code-projects/.claude-plugin/plugin.json` on every plugin change.
- A new misread or any other kit fix goes into `skills/making-walkthroughs/scripts/` in a plugin PR, with the version bump and an eval task.
- Before the first push of a plugin change, run the leak check its brief carries; the pattern is private and never committed.

## When it fails

- **The coordinator doesn't load the map.** The pointer line is missing from the project instructions; run setup again (A11).
- **A stage keeps asking for a setting.** It is unset; let the stage propose it and approve the coordinator's write, or add it through setup.
- **`voice.py: error: the following arguments are required: --voice, --lang, --speed`.** The walkthrough setting is unset; the kit has no defaults. Set it.
- **Text renders in the wrong font.** A font missing from `fonts/` beside `scenes.html` silently falls back; add the design system's font files to `fonts/` and point `scenes.html`'s `@font-face` rules at them.
- **`design token --accent is unfilled in scenes.html`** (or another role, `--radius`, `--margin`). Fill it in `scenes.html`'s `:root` from the design-system setting.
- **The install reports a missing dependency.** Check the marketplace is added and the upstream repository is reachable ([ADR-0008](decisions/0008-code-projects-declares-its-upstream-plugins-unpinned-and-uncopied.md), A6).
- **An old skill copy loads.** Remove the account copy (A10).
- **A leak reached a pushed branch.** It is permanent; tell the owner.

See also: [assumptions](assumptions.md) A6, A9 to A11.
