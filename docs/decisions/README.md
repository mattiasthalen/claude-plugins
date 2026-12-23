# Decisions

Architecture decision records for this marketplace, in Michael Nygard's format. Records from before the 2026-11-10 rebuild are in git history and are not continued here.

## Index

| ADR | Title | Status |
|-----|-------|--------|
| [0001](0001-sdlc-is-a-flow-skill-and-an-intent-skill-that-delegate-every-step.md) | sdlc is a flow skill and an intent skill that delegate every step | Superseded by ADR-0004 and ADR-0006 |
| [0002](0002-upstream-plugins-follow-their-default-branch-unpinned-and-uncopied.md) | Upstream plugins follow their default branch, unpinned and uncopied | Superseded by ADR-0008 |
| [0003](0003-working-documents-stay-out-of-the-repository.md) | Working documents stay out of the repository; only ADRs, assumptions and the lexicon are committed | Superseded by ADR-0007 |
| [0004](0004-code-projects-replaces-sdlc.md) | code-projects replaces sdlc | Accepted |
| [0005](0005-projects-supply-their-own-settings-and-rules.md) | Projects supply their own settings and rules; the plugin names none | Accepted |
| [0006](0006-skill-lines-are-earned-after-delivery.md) | Skill lines are earned after delivery | Accepted |
| [0007](0007-working-documents-live-in-the-projects-shared-files.md) | Working documents live in the project's shared files; a change commits only lasting records | Accepted; partly superseded by ADR-0010 |
| [0008](0008-code-projects-declares-its-upstream-plugins-unpinned-and-uncopied.md) | code-projects declares its upstream plugins, unpinned and uncopied | Accepted |
| [0009](0009-each-thread-owns-its-artifacts.md) | Each thread owns its artifacts; a gap goes back to the stage that wrote it | Accepted |
| [0010](0010-an-epic-ships-as-a-stack-of-slices.md) | An epic ships as a stack of slices, each one pull request of whole stories | Accepted |
| [0011](0011-projects-tell-the-matriarch-as-it-happens.md) | Projects tell The Matriarch as it happens; one daily check-in catches the rest | Accepted |
| [0012](0012-projects-reach-the-matriarchs-rules-through-one-plain-name-line.md) | Projects reach The Matriarch's rules through one plain-name line in their instructions | Accepted |

## Conventions

- This index is the canonical list of ADRs; keep it in step with the files.
- Filenames: `NNNN-kebab-case-title.md`, numbered sequentially.
- An ADR records one decision that is architecturally significant and hard to change later.
- Status is one of: Proposed, Accepted, Rejected, Deprecated, Superseded.
- An Accepted ADR's body is never rewritten. A new ADR supersedes it when the decision is overturned or changes in substance; anything else is appended as a dated addendum.
