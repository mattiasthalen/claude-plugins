---
name: "scoping-epics"
description: "Scope stage of delivering-epics: interview the owner on intent, capture an epic with user stories and checkable acceptance criteria. Load in a Scope thread."
---

Turn a pitch into an epic a designer can work from. Map, roles, naming and shared rules: `delivering-epics`.

## Steps

1. **Read** what exists: linked tickets, the thread that sparked this, project memory on the subject. **Done:** you can state the problem in one sentence.
2. **Interview** the owner on intent, one question at a time: the problem, who it serves, what done looks like, what is out of scope. **Done:** every story below can be written without guessing.
3. **Draft** the epic and stories in `scope/<epic>/epic-draft.md`. Each story can ship alone and ships in its slice; two outcomes that can't ship apart are one story. Each story: who, what, why, plus acceptance criteria an observer can check (given/when/then or a measurable result). **Review** the draft before capture: a fresh reviewer subagent checks each story can ship alone, two outcomes that can't ship apart are one story, no blocked-by cycle, and every criterion is checkable; each finding goes to its own fresh adversarial subagent, and only confirmed findings change the draft. **Done:** every criterion checkable, every out-of-scope item named, every confirmed finding folded in, owner agrees.
4. **Capture** in the tracker: back up each ticket you will change to `scope/<epic>/ticket-backup/<key>.json`, then create or update the epic and its stories and link them. When one story needs another first, record a blocked-by relation the way the tracker setting says. Blocked-by relations form no cycle: stories that need each other are one story (step 3). **Done:** the tracker matches the draft, every blocked-by relation recorded, none in a cycle.
5. **Report** the epic key and draft path to the coordinator. Resolve.
