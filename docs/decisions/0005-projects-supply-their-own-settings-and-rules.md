# ADR-0005 — Projects supply their own settings and rules; the plugin names none

**Status:** Accepted (2026-12-09)

## Context

The stage skills carried one employer's values: its tracker and statuses, warehouse, walkthrough voice, design system and narration preference. The marketplace repository is public, and the skills should work for any project.

## Decision

The plugin names no project's values. A project supplies them in its instructions: project settings (tracker, walkthrough voice, design system, usage-guide path, narration) and project rules, each tagged with the stage it applies to or with all stages. The `setting-up-projects` skill gathers them from the owner and the coordinator writes them on the owner's approval, together with the line that tells the coordinator to load the map. A stage that needs an unset setting asks the owner. Where a project rule contradicts a skill step, the project rule wins.

Rejected:

- **Employer values as defaults in the plugin:** published in a public repository.
- **Settings in project memory:** memory is notes, not standing rules.
- **Copying the map and rules into each project:** a plugin update would not reach projects already set up.
- **Silent defaults for unset settings:** a wrong guess goes unnoticed.

## Consequences

- An employer project runs setup once to get its old behaviour back.
- A project rule can override any skill step, so a project can drift from the flow without a plugin change.
