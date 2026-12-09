---
name: "scoping-epics"
description: "Scope stage of delivering-epics: interview the owner on intent, capture an epic with user stories and checkable acceptance criteria. Load in a Scope thread."
---

Turn a pitch into an epic a designer can work from. Map, roles, naming and shared rules: `delivering-epics`.

## Steps

1. **Read** what exists: linked tickets, the thread that sparked this, project memory on the subject. **Done:** you can state the problem in one sentence.
2. **Interview** the owner on intent, one question at a time: the problem, who it serves, what done looks like, what is out of scope. **Done:** every story below can be written without guessing.
3. **Draft** the epic and stories in `scope/<epic>/epic-draft.md`. Each story ships alone, as one PR; two outcomes that can't ship apart are one story. Each story: who, what, why, plus acceptance criteria an observer can check (given/when/then or a measurable result). **Done:** every criterion checkable, every out-of-scope item named, owner agrees.
4. **Capture** in the tracker: back up each ticket you will change to `scope/<epic>/ticket-backup/<key>.json`, then create or update the epic and its stories and link them. **Done:** the tracker matches the draft.
5. **Report** the epic key and draft path to the coordinator. Resolve.
