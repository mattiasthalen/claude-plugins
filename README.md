# claude-plugins

Mattias Thalén's personal Claude Code plugin marketplace.

```bash
claude plugin marketplace add mattiasthalen/claude-plugins
claude plugin install code-projects@mattiasthalen
```

## Plugins

- **code-projects**: Mattias's way of working in Claude Code projects: set up a project, then take an epic through scope, design, plan, build and walkthrough, one thread per stage.
- **design**, **implementation** ([the-exodus/claude-design-skills](https://github.com/the-exodus/claude-design-skills)) and **mattpocock-skills** ([mattpocock/skills](https://github.com/mattpocock/skills)): listed unpinned from their own repositories and installed with `code-projects` as its dependencies; an install follows each one's released version, and `design` its release tags (ADR-0008).

## Layout

```
.claude-plugin/marketplace.json   one entry per plugin
plugins/<name>/                   a local plugin
docs/decisions/                   ADRs; docs/lexicon.md and docs/assumptions.md beside them
evals/<plugin>/                   eval suites, e.g. evals/code-projects/, run in-session (evals/README.md)
tests/check_repo.sh               the repository's shape; CI runs it
```
