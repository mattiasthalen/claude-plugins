# Assumptions

What this marketplace's designs rest on without having verified, each with how you would know it stopped holding, plus measured facts that would cost time to rediscover.

## Standing

| Id | Assumption | Area | Stops holding when |
|----|------------|------|--------------------|
| A4 | Upstream plugins release by bumping `version` in their `plugin.json`, and Mattias runs `claude plugin update` to pick a release up (auto-update is off for this marketplace). `design` also needs a `design--v<version>` tag, since `implementation`'s `design >=0.7.0` makes updates resolve at the highest matching tag (measured below). | marketplace / upstream | An upstream drops `version`, or `implementation` drops or changes its range on `design`. |

## Measured

- 2026-11-10, CLI 2.1.322, in fresh configs: `implementation` declares `{ "name": "design", "version": ">=0.7.0" }`, so a dependency on `design` installs and updates at its highest matching `design--v*` tag. A plugin that lists `design` without a range installs it from the marketplace's default-branch copy; the first `claude plugin update design` then moves it to the tag (0.10.1 at `409c7db`, then `0.10.1-ab683bd61951`). Installing `implementation` alone installs the tag directly.
- 2026-11-10, CLI 2.1.322: `claude plugin validate` alone does not fetch upstream sources (a wrong upstream `path` passes validate and fails install).
- 2026-11-10, CLI 2.1.322, read from the bundle: a `regex` grader compiles as `new RegExp(pattern, flags)` with `flags` defaulting to empty, and a `tool_used` grader's `input_match` compiles with no flags. Neither uses `u`; patterns are still checked under `u`, which accepts a subset of what the runner accepts.
- 2026-11-10, CLI 2.1.322, read from the bundle: a `tool_used` grader's `input_match` is tested against `JSON.stringify(input)`, compact. A `regex` grader on `trace` is tested against `trace.map(JSON.stringify).join("\n")`, one whole stream-json event per line, so a pattern anchored with `^`, `$` or the `m` flag sees the event, not the bare `tool_use` block.

From an eval spike, Claude Code on Linux cloud, `claude-opus-5-5`, 2026-11-10:

- `claude plugin eval` starts every run bare: no user settings, CLAUDE.md, memory, hooks or other plugins. Candidate preferences go in through `append_system_prompt`.
- AskUserQuestion is never offered in eval runs, even when listed in `allowed_tools`.
- The Artifact tool is off in eval runs, and `$TMPDIR` and home are read-only, so the proof can only be graded as shown inline.
- The git directory is read-only in the eval sandbox wherever it lives, so a case ends at its first commit attempt.
- Evals need `bubblewrap` and `socat` installed, or every case granting Bash refuses to start.
- Built-in skills (`code-review`, `simplify`, `dataviz`, `deep-research`) still load in eval runs.
- A `not_contains` grader passes vacuously on a run that errored; read `error` before trusting a score.
