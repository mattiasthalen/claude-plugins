---
name: "setting-up-projects"
description: "Set up a project for delivering-epics: interview the owner for its project settings and project rules, propose the instructions block, and have the coordinator write it. Load in a Set up project thread, or when a project's settings or rules need adding or changing, or after a plugin update."
---

Give a project what the stage skills need from it: its **project settings** and **project rules**, in its project instructions. The map and shared rules stay in the plugin (`delivering-epics`), so a plugin update reaches every project. After setup, no rule appears both in the block and in the instructions outside it, nor both in the block and in an installed skill; kept lines, "also in memory" lines and a line the owner placed against the bar may stay where they are. Thread title: `Set up project`. Run it again to change a setting or a rule, or after a plugin update.

## Steps

1. **Read** the project instructions as they stand, including any block an earlier setup wrote; project memory; and the owner's preferences. When the thread can't see the preferences, ask the owner to paste them. **Done:** you know which settings are set and hold every line from these sources that touches the stages, each with its source.
2. **Interview** the owner, one question at a time: each setting below, or part of one, that is unset or that the owner wants changed, then project rules, anything the project does differently from a skill step or adds to it. Tag each rule with a stage (scope, design, plan, build, walkthrough), `spike`, `triage`, or `all`. **Done:** every setting has a value or the owner leaves it unset; every rule has a tag.
3. **Sort** every line from step 1, on a re-run each rule in the existing block too, into one fate, judging "covered" by reading the installed skills; split a line that holds several rules and sort each rule:
   - **covered**: an installed skill already does it; name the skill. A covered block rule leaves the block, unless tagged `(owner's call)` (below).
   - **moved** into the block; name the rule and its tag. A line whose rule goes into the block is moved, never kept.
   - **kept** where it is; an uncovered block rule is kept in the block.

   On a re-run the block as it stands wins: a block rule tagged `(owner's call)` stays as it is and is never sorted as covered.

   Mark each line no installed skill covers whose fate only the owner can choose as "your call", with your suggested fate, so every fate offered meets the bar; on a re-run, suggest a "your call" line where it stands now, so a plain yes keeps his earlier answers.

   **Done:** every line has a fate, and the proposed block meets the bar, interview rules included, `(owner's call)` lines aside: none is also in an installed skill or elsewhere in the instructions.
4. **Check the sort.** A fresh reviewer subagent gets the lines, their sources, the installed skills and the sort, not your reasoning, and reports findings. Each finding goes to its own fresh adversarial subagent, which confirms or refutes it. Only confirmed findings change the sort. **Done:** every finding is confirmed or refuted, and the sort holds the confirmed ones.
5. **Propose** the whole block (Block below), its pointer and version lines included, plus the final sort: each line with its source and fate. List memory lines whose rule moves into the block under "also in memory"; they stay in memory. List the "your call" lines with your suggested fates; his one reply settles them with the rest, and the sort check, which ran before, never overrules his answer. A project rule that contradicts a skill step wins, so word each rule as what the project does. If the owner says no, nothing is written; revise with him and propose again. **Done:** owner says yes; each "your call" line he doesn't name takes your suggested fate.
6. **Write** on that one yes, with no second approval. His answers win: a line his reply still puts where it breaks the bar is exempt, like a kept line, and is written as he said, without proposing again; in the block it ends with `(owner's call)`. Send the block and the superseded instruction lines (those outside the block that are covered or moved) to the coordinator, which writes the block in place of any earlier one, so the instructions never hold two, and removes those lines. Give the owner the list of preference lines covered or moved, to remove himself. Setup never edits project memory. **Done:** the coordinator confirms the write, and the owner has his list.
7. **Report** to the coordinator. Resolve.

## Settings

- **tracker**: the tool and how it is reached; the epic container; the epic key format branch names use (for example `M-<milestone number>`, or the tracker's own epic key); ticket key format; how a blocked-by relation between stories is recorded; review, blocked, paused, in-progress, and done statuses; the won't-do recipe (how a ticket is closed as not done); optionally a bug type; the columns Leave it better screens; how epic, story, task and subtask map to the tool.
- **walkthrough**: voice, language, speed.
- **design system**: name, where to find it, token snapshot (colours for ink, paper, surface, accent, highlight, error, muted, mark, success and action; fonts; radius and page margin, in any CSS length).
- **usage guide**: landing path, title.
- **narration**: how much build threads post.
- **triage**: morning start time, check hours, time zone, board location.

## Block

`<version>` is the installed code-projects version, read from the installed plugin's `plugin.json`, as the coordinator reads it (`delivering-epics`, Setup re-run).

```markdown
## Delivering epics

Coordinator: load `code-projects:delivering-epics` when coordinating stage work or triage
Set up with code-projects <version>.

### Project settings

- tracker: …
- walkthrough: …
- design system: …
- usage guide: …
- narration: …
- triage: …

### Project rules

- [all] …
- [build] …
```
