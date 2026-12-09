---
name: "planning-epics"
description: "Plan stage of delivering-epics: check a closed design's stories each ship alone, order them into one stack, one self-sufficient brief each. Load in a Plan thread."
---

Order the epic's **stories** into one PR stack: each one shippable, testable, a PR on its own. Map, roles, naming and shared rules: `delivering-epics`.

## Steps

1. **Read** the design (`design/<epic>/`), the epic's stories and any spike findings. **Done:** every acceptance criterion traced to a design branch.
2. **Check** each story ships alone; merge any that can't, closing the absorbed ticket as a duplicate of the kept one. Name each for what it delivers, in the domain's language (Naming). **Done:** every acceptance criterion owned by exactly one story.
3. **Order** them into one stack: each branch on the story below it, the first on main. **Done:** each story has a position and a base branch.
4. **Brief** each story in `plan/<epic>/brief-<i>-<story>.md`: goal, acceptance criteria, edge cases, branch, base, dependencies, and the design records it commits (draft path, repo path), including the usage guide sections it writes. The brief plus its base branch (main or the story below) is the build thread's whole input. **Done:** a builder reading only the brief and its base branch can finish without asking; every drafted ADR, lexicon change and assumption is committed by exactly one story, the one whose change it explains; every usage guide section is written by the story that ships what it describes.
5. **Summarize** in `plan/<epic>/plan.md`: story order, bases and briefs, ticket key per story. Back up tickets you change to `plan/<epic>/ticket-backup/<key>.json`, then sync the tracker. **Done:** the tracker has one story ticket per story under the epic.
6. **Approve**: the owner reviews the plan. **Done:** owner approves.
7. **Report** the plan path and each story's brief path to the coordinator. Resolve.
