---
name: "planning-epics"
description: "Plan stage of delivering-epics: check a closed design's stories each ship alone, order the epic's stories into slices, one PR stack, one self-sufficient brief per slice. Load in a Plan thread."
---

Order the epic's **stories** into **slices**, one PR stack: each slice is one branch, one PR, one build and one walkthrough, holding one or more whole stories. Map, roles, naming and shared rules: `delivering-epics`.

## Steps

1. **Read** the design (`design/<epic>/`), its epic brief (`design/<epic>/brief.md`), the epic's stories with their blocked-by relations, and any spike findings. **Done:** every acceptance criterion traced to a design branch.
2. **Check** each story ships alone; merge any that can't, closing the absorbed ticket as a duplicate of the kept one. Name each for what it delivers, in the domain's language (Naming). A blocked-by cycle goes back to scope through the coordinator; plan waits for the fixed relations. **Done:** every acceptance criterion owned by exactly one story, no blocked-by cycle.
3. **Form slices**: put every story in exactly one slice. Slice 1 is the thinnest set of stories usable end to end (on existing code, the first widening); each later slice widens, so something new works end to end after it merges. Add an enabling slice only when the next slice needs it. One slice is fine; split only when one PR is too big to review. No story sits in a slice below one holding a story that blocks it. Name each slice for what it makes usable, and pick the epic topic for the branches once (`delivering-epics`, Naming). **Done:** each slice has a position, a name, a branch and a base (the default branch for slice 1, else the slice below).
4. **Brief** each slice in `plan/<epic>/brief-<i>-<slice>.md`, cut from the epic brief: position and name, goal, branch, base, its stories with their keys, acceptance criteria and edge cases, preconditions (a blocker outside the epic is named here, never pulled into a slice), the records it commits (draft path, repo path), the usage guide sections it writes, and the target version if the project versions per slice. **Done:** a builder reading only the brief and its base branch can finish without asking; every drafted ADR, lexicon change and assumption is committed by exactly one slice, the first that needs it; every usage guide section is written by the slice that ships what it describes.
5. **Summarize** in `plan/<epic>/plan.md`: the slices in order, with names, branches, bases, brief paths and their stories' ticket keys. Back up tickets you change to `plan/<epic>/ticket-backup/<key>.json`, then sync the tracker. The tracker keeps epic, story, task and subtask; nothing is filed for a slice. **Done:** the tracker has one story ticket per story under the epic.
6. **Approve**: the owner reviews the plan. **Done:** owner approves.
7. **Report** the plan path and each slice's brief path to the coordinator. Resolve.

**Reopened for a gap**, once design has closed it: re-cut the briefs of the slices the gap touches and update `plan.md`. A built slice keeps its stories (`delivering-epics`, Stack). A gap that moves a story out of an unbuilt slice may rename that slice. Report the re-cut briefs to the coordinator. Resolve.
