# claude-plugins

Mattias Thalén's personal Claude Code plugin marketplace.

```bash
claude plugin marketplace add mattiasthalen/claude-plugins
claude plugin install <plugin>@mattiasthalen
```

## Plugins

- **design**, **implementation** ([the-exodus/claude-design-skills](https://github.com/the-exodus/claude-design-skills)) and **mattpocock-skills** ([mattpocock/skills](https://github.com/mattpocock/skills)): listed unpinned from their own repositories, so an install follows each one's released version, and `design` its release tags.

## Layout

```
.claude-plugin/marketplace.json   one entry per plugin
plugins/<name>/                   a local plugin
docs/decisions/                   ADRs; docs/lexicon.md and docs/assumptions.md beside them
evals/<plugin>/                   eval suites, run in-session (evals/README.md)
tests/check_repo.sh               the repository's shape; CI runs it
```
