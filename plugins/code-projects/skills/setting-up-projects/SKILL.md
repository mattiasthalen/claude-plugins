---
name: "setting-up-projects"
description: "Set up a project for delivering-epics: interview the owner for its project settings and project rules, propose the instructions block, and have the coordinator write it. Load in a Set up project thread, or when a project's settings or rules need adding or changing."
---

Give a project what the stage skills need from it: its **project settings** and **project rules**, in its project instructions. The map and shared rules stay in the plugin (`delivering-epics`), so a plugin update reaches every project. Thread title: `Set up project`. Run it again to change a setting or a rule.

## Steps

1. **Read** the project instructions as they stand, including any block an earlier setup wrote. **Done:** you know which settings are set, which rules exist, and what else in the instructions touches the stages.
2. **Interview** the owner, one question at a time: each setting below, or part of one, that is unset or that the owner wants changed, then project rules, anything the project does differently from a skill step or adds to it. Tag each rule with a stage (scope, design, plan, build, walkthrough), `spike`, or `all`. **Done:** every setting has a value or the owner leaves it unset; every rule has a tag.
3. **Propose** the whole block (Block below), its pointer line included, for the owner to read. A project rule that contradicts a skill step wins, so word each rule as what the project does. **Done:** owner says yes.
4. **Write**: send the approved block to the coordinator to write into the project instructions. On a re-run it replaces the earlier block in place; the instructions never hold two. **Done:** the coordinator confirms the block is written.
5. **Report** to the coordinator. Resolve.

## Settings

- **tracker**: the tool and how it is reached; the epic container; the epic key format branch names use (for example `M-<milestone number>`, or the tracker's own epic key); ticket key format; how a blocked-by relation between stories is recorded; review, blocked and paused statuses; the columns Leave it better screens; how epic, story, task and subtask map to the tool.
- **walkthrough**: voice, language, speed.
- **design system**: name, where to find it, token snapshot (colours for ink, paper, surface, accent, highlight, error, muted, mark, success and action; fonts; radius and page margin, in any CSS length).
- **usage guide**: landing path, title.
- **narration**: how much build threads post.

## Block

```markdown
## Delivering epics

Coordinator: load `code-projects:delivering-epics` when coordinating stage work

### Project settings

- tracker: …
- walkthrough: …
- design system: …
- usage guide: …
- narration: …

### Project rules

- [all] …
- [build] …
```
