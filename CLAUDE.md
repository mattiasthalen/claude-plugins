# claude-plugins

Personal Claude Code plugin marketplace; `README.md` has the layout.

- One plugin per directory under `plugins/`; its directory, `plugin.json` `name` and marketplace entry `name` match.
- Every plugin change bumps `version` in its `plugin.json`, the only place a local plugin's version lives.
- Run `tests/check_repo.sh` before committing; CI runs the same.
- A skill change ships when it works; a following delivery earns or cuts its lines with eval cases, as `evals/README.md` describes (ADR-0006).
- Every delivery that changes a skill files an eval task under its epic (ADR-0006).
- Only ADRs, `docs/assumptions.md`, `docs/lexicon.md` and an epic's usage guide are committed from a design: each ADR, lexicon change and assumption in the first slice PR that needs it, each usage-guide section with the slice that ships what it describes; working documents stay in the project's shared files (ADR-0007).
