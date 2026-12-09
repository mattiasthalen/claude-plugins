---
name: "designing-epics"
description: "Design stage of delivering-epics: run the design interview on a scoped epic, close every branch with its rationale, save the design tree. Load in a Design thread."
---

Turn a scoped epic into a closed design a planner can order into stories. Map, roles, naming and shared rules: `delivering-epics`.

## Steps

1. **Read** the epic and its stories, the scope draft (`scope/<epic>/epic-draft.md`), and prior art: ADRs, related branches, project memory. **Done:** every acceptance criterion is in view.
2. **Interview**: run `design:design-interview`. When asking the owner to choose, show the shape: a YAML sketch or a mockup. Name every concept by intent, in the domain's language (Naming); a mechanism name gets an intent-revealing proposal. **Done:** every branch closed by the owner's explicit confirmation; evidence from the repo, ADRs or scope only proposes a closure.
3. **Spike** an open question the interview can't close: ask the coordinator for `Spike: <question>`. One question; the spike reports back to this thread. Record its findings path in the branch's rationale. **Done:** the branch closes on the spike's answer.
4. **Save** the tree in `design/<epic>/tree.md`, in the project's shared files, not the repo. Sections: status, scope, prior art, assumptions, branches (#, branch, state, rationale), final shape, ADR-worthy, lexicon, usage guide, tracker candidates. Example: `design/order-export-history/tree.md`. **Done:** the tree stands alone for a planner who never saw the interview.
5. **Review**: a fresh-context reviewer reads the tree against the epic; reopen or add branches it finds, then record the review in the tree. **Done:** review items closed.
6. **Capture** the durable records with design-interview's capture: draft ADRs (`design:adr`), lexicon changes (`design:lexicon`), the assumptions record and the **usage guide outline** in `design/<epic>/`, each naming the repo path it lands at. The usage guide is for teammates who use and maintain the new functionality, not for its designers: who reads it, the tasks they do (tutorial first, how-to after), the rules the functionality brings that they must keep (types, parsing, naming), and how to recover when it fails. It links the ADRs, lexicon and assumptions rather than repeating them. It lands at the usage-guide setting's path, under its title. Builds commit them; this thread never branches. File tracker candidates in the tracker's backlog on the owner's go. **Done:** every ADR-worthy branch has a draft ADR, new or changed lexicon entries and standing assumptions are drafted, the usage guide outline covers every task and failure a teammate meets, candidates filed or declined.
7. **Report** the tree and record paths to the coordinator. Resolve.
