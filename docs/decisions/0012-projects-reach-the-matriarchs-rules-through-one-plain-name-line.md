# ADR-0012 — Projects reach The Matriarch's rules through one plain-name line in their instructions

**Status:** Accepted (2026-12-22)

## Context

Every connected project's coordinator needs the same rules for working with The Matriarch: what to send, when, in what shape, and what to do with her messages. [ADR-0005](0005-projects-supply-their-own-settings-and-rules.md) rejected copying the flow's rules into each project, because a change would not reach projects set up earlier. The rules start as skills in the owner's account while he tries them, move into code-projects when he is happy, and the plugin is to be renamed, so the skill's prefixed name will change twice. Projects not set up with code-projects connect to her too.

## Decision

The rules live in one skill, `reporting-to-the-matriarch`, which The Matriarch loads as well, so both sides read one message format. Each connected project's instructions carry one pointer line that names her project and the skill by its plain name, with no plugin prefix. Her first message to a project asks its coordinator to add that line. Each report names the version of the skill it followed; when it is older than hers, she asks that coordinator to load the skill again and meanwhile takes any report she can understand.

Rejected:

- **Copying the rules into each project's instructions, with her re-sending changes:** a change misses projects she cannot reach, and the copies drift (ADR-0005).
- **`setting-up-projects` writing the line:** every project would have to re-run setup, and projects not on the flow would never get it.
- **Naming the skill with its plugin prefix:** the line would break when the skill moves from the owner's account into the plugin, and again when the plugin is renamed.

## Consequences

- A change to the skill reaches each project in its next session; a running coordinator keeps its older copy until then, which the version check catches.
- The design rests on a plain skill name resolving to the plugin's prefixed skill; if it does not, every pointer line names the prefix and changes with the rename.
- A coordinator that does not add the line leaves the owner to paste it.
