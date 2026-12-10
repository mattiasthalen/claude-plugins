# Lexicon

The words someone needs defined to talk about using or developing this marketplace's plugins. A term earns an entry only if it is language rather than code, needs defining beyond its ordinary meaning, and is the one word for its concept.

**coordinator** — The Claude in a Claude Code project that talks with the owner in the project chat and starts and steers the threads; it does no *stage*'s work. Distinct from a thread's Claude, which owns one *stage*.

**epic** — The body of work one run of the flow scopes, designs and plans: a problem, its *stories*, and what is out of scope. Distinct from the tracker's epic container (a milestone, an epic ticket), which holds it.

**project rule** — A rule the project adds to the flow in its instructions. Distinct from a *project setting*, which supplies a value. See [ADR-0005](decisions/0005-projects-supply-their-own-settings-and-rules.md).

**project setting** — A value the project supplies in its instructions, such as its tracker, walkthrough voice or design system. Distinct from Claude Code's settings files, which configure the harness.

**slice** — An ordered group of an *epic*'s *stories* that together work end to end, shipped as one pull request on one branch. Distinct from a *story*, which is tracked as a ticket while a slice is not, and from a user journey, which is the order a user takes steps rather than the order the team ships. See [ADR-0010](decisions/0010-an-epic-ships-as-a-stack-of-slices.md).

**stage** — One of the flow's five phases (scope, design, plan, build, walkthrough). Distinct from a step, a numbered part of a stage's skill.

**story** — One outcome of an *epic* that can ship alone; it ships in its *slice*. Two outcomes that cannot ship without each other are one story.

**walkthrough** — A narrated, captioned video of a *slice*, a design or a pull request, watched instead of reading it.
