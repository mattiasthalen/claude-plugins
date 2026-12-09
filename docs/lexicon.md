# Lexicon

The words someone needs defined to talk about using or developing this marketplace's plugins. A term earns an entry only if it is language rather than code, needs defining beyond its ordinary meaning, and is the one word for its concept.

**coordinator** — The Claude in a Claude Code project that talks with the owner in the project chat and starts and steers the threads; it does no *stage*'s work. Distinct from a thread's Claude, which owns one *stage*.

**epic** — The body of work one run of the flow scopes, designs and plans: a problem, its *stories*, and what is out of scope. Distinct from the tracker's epic container (a milestone, an epic ticket), which holds it.

**project rule** — A rule the project adds to the flow in its instructions. Distinct from a *project setting*, which supplies a value. See [ADR-0005](decisions/0005-projects-supply-their-own-settings-and-rules.md).

**project setting** — A value the project supplies in its instructions, such as its tracker, walkthrough voice or design system. Distinct from Claude Code's settings files, which configure the harness.

**small change** — A change the requester has called small, in their own words. It skips the intent and design steps and starts at tests first. Only the requester makes a change small; the flow never proposes or asks it.

**stage** — One of the flow's five phases (scope, design, plan, build, walkthrough). Distinct from a step, a numbered part of a stage's skill.

**story** — One independently shippable outcome of an *epic*. Two outcomes that cannot ship without each other are one story.

**walkthrough** — A narrated, captioned video of a *story*, a design or a pull request, watched instead of reading it.
