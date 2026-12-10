---
name: "building-stories"
description: "Build stage of delivering-epics: turn one story brief into a tested, reviewed branch with its PR body drafted. Load in a Build thread."
---

Input: the base branch (main or the story below) plus the story brief, nothing else. Output: branch `<story-key>-<story-kebab>` on the brief's base, green, PR body drafted. Map, roles, naming and shared rules (Tracker sync, Stack, Ready): `delivering-epics`.

Narrate as the project's narration setting says.

## Steps

1. **Tests**: subagent A, isolated worktree, given only the base branch and the brief, writes tests from the acceptance criteria and edge cases. **Done:** every criterion and edge case has a test, red on the base branch.
2. **Implementation**: subagent B, isolated worktree, given only the base branch and the brief, implements per the brief and commits the design records (ADRs, lexicon, assumptions) the brief names, where the brief says, and writes the usage guide sections it names with `writing-usage-guides`, from the built code. **Done:** the brief's goal is built.
3. **Review**: a reviewer agent checks both against the brief and surfaces every ambiguity in it, and every mechanism name with its intent-revealing replacement (Naming). A fresh-context reader loads `writing-usage-guides`, follows the usage guide on the branch as written, and checks it against the skill's done-when list; every item passes. Resolve ambiguity with the owner, never by guessing. Merge both onto the branch. **Done:** tests green on the branch, no ambiguity open, every `writing-usage-guides` done-when item passes.
4. **Polish**: `/simplify`, then `implementation:review-cycle`. **Done:** review cycle green.
5. **PR body**: draft with `mattpocock-skills:pr` into `build/<epic>/pr-body-<i>.md`. Use only its sections: Summary, Evidence, Merge Danger. No separate section for the walkthrough: its page link is the first bullet under Evidence. No session or thread link beyond the attribution lines the session requires. Exactly one footer: the attribution footer the session requires. After opening or editing the PR, read the body back and remove any footer a tool added. **Done:** every acceptance criterion is addressed in the body, and the body has the three sections and one footer.
6. **Draft PR**: open the PR as a **draft**; leave the ticket as is. Report the branch and PR link to the coordinator.
7. **Walkthrough**, when the coordinator relays the walkthrough page: add its link as the first bullet under Evidence; ask the owner to approve it and to share the page with the org. A fix pushed after this goes to the coordinator, so the stories above rebase (`delivering-epics`, Stack). **Done:** owner approves. Resolve.
8. **Rebase**, when the coordinator reopens this thread for a fix on the story below: rebase on the base branch, re-run the tests, push, and report to the coordinator so the walkthrough is re-run. **Done:** branch green on the fixed base, owner approves the new walkthrough. Resolve.
9. **Ready**, when the coordinator wakes you once every walkthrough of the epic is approved: mark the PR ready for review and move its ticket (Tracker sync).
