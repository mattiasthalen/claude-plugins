---
name: "building-stories"
description: "Build stage of delivering-epics: turn one slice brief into a tested, reviewed branch with its PR body drafted. Load in a Build thread."
---

Input: the base branch (the default branch or the slice below) plus the slice brief, nothing else. Output: branch `<epic-key>-<epic-topic>/slice-<n>` on the brief's base, green, holding no merge commits, PR body drafted. Map, roles, naming and shared rules (Roles, Tracker sync, Stack, Ready): `delivering-epics`.

Narrate as the project's narration setting says.

## Steps

1. **Tests**: subagent A, isolated worktree, given only the base branch and the brief, writes tests from the acceptance criteria and edge cases of every story in the brief. They land as a commit on the slice branch, never on a side branch merged in. **Done:** every criterion and edge case has a test, red on the base branch, committed on the slice branch.
2. **Implementation**: subagent B, isolated worktree, given only the base branch and the brief, implements per the brief and commits the design records (ADRs, lexicon, assumptions) the brief names, where the brief says, and writes the usage guide sections it names with `writing-usage-guides`, from the built code. **Done:** the brief's goal is built.
3. **Review**: a reviewer agent checks both against the brief and surfaces every gap in it, wording included, and every mechanism name with its intent-revealing replacement (Naming). A fresh-context reader loads `writing-usage-guides`, follows the usage guide on the branch as written, and checks it against the skill's done-when list; every item passes. A gap: stop work on that part, report it to the coordinator (`delivering-epics`, Roles) and carry on with the rest; never edit the brief. Resume that part from the re-cut brief the coordinator passes back; if the re-cut renames the slice, rename the PR. Bring the implementation onto the slice branch by cherry-pick or rebase, never `git merge`. **Done:** tests green on the branch, every gap reported, every `writing-usage-guides` done-when item passes.
4. **Polish**: `/simplify`, then `implementation:review-cycle`. **Done:** review cycle green.
5. **PR body**: draft with `mattpocock-skills:pr` into `build/<epic>/pr-body-<i>.md`. The PR title is the slice name; the body closes each of its stories. Use only its sections: Summary, Evidence, Merge Danger. No separate section for the walkthrough: its page link is the first bullet under Evidence. No session or thread link beyond the attribution lines the session requires. Exactly one footer: the attribution footer the session requires. After opening or editing the PR, read the body back and remove any footer a tool added. **Done:** `git log --merges <base>..HEAD` prints nothing (rebase any merge commit out), every acceptance criterion is addressed in the body, the body closes every story in the brief, and it has the three sections and one footer.
6. **Draft PR**: open the PR as a **draft** against the brief's base; leave the tickets as they are. Report the branch and PR link to the coordinator.
7. **Walkthrough**, when the coordinator relays the walkthrough page: add its link as the first bullet under Evidence; ask the owner to approve it and to share the page with the org. Approval makes the slice built (`delivering-epics`, Stack). A fix pushed after this stays within this slice's stories (Stack) and goes to the coordinator, so the slices above rebase. **Done:** owner approves. Resolve.
8. **Rebase**, when the coordinator reopens this thread for a fix on the slice below: `git rebase --onto <new-base> <old-base>`; re-run the tests, push, and report to the coordinator so the walkthrough is re-run. **Done:** branch green on the fixed base, owner approves the new walkthrough. Resolve.
9. **Ready**, when the coordinator wakes you once every walkthrough of the epic is approved: mark the PR ready for review and move every story it closes (Tracker sync).
