# ADR-0002 — Upstream plugins follow their default branch, unpinned and uncopied

**Status:** Superseded by [ADR-0008](0008-code-projects-declares-its-upstream-plugins-unpinned-and-uncopied.md) (2026-12-09)

## Context

`sdlc` depends on three plugins it does not own: Tobias Karlsson's `design` and `implementation` (the-exodus/claude-design-skills) and Matt Pocock's `mattpocock-skills` (mattpocock/skills, a plugin at its repo root). The first `sdlc` pinned design and implementation to a commit in the marketplace and copied Pocock's `pr` skill into itself, with a script and a weekly workflow to detect drift and open refresh PRs.

## Decision

The marketplace lists all three from their own repositories with no `sha`, so each follows its default branch and its own `plugin.json` version. `sdlc` declares them as dependencies, so installing `sdlc` installs the flow's skills. Nothing upstream is copied into this repository.

Rejected:

- **Pinning each to a commit:** every upstream fix waits for a bump here, and the bump machinery (vendor script, drift workflow, refresh PRs) is more to maintain than the flow itself.
- **Copying the upstream skills into `sdlc`:** every upstream fix has to go through our copy, and the copy can be edited by accident.

## Consequences

- An upstream change can break the flow without any change here. The eval suite catches it only when it is run, which is in-session, before a pull request, since CI has no model token.
- The eval runs fetch upstream at its default branch, so two runs on different days can load different upstream skills. A result is only comparable to another taken the same day.
- There is no vendor script, vendor manifest or refresh workflow.

## Addendum 2026-11-10

"Follows its default branch" holds for what the marketplace fetches, not for what an installed copy runs. Claude Code keys an installed plugin by the `version` in its `plugin.json`, and all three upstreams set one (design 0.10.1, implementation 0.2.0, mattpocock-skills 1.3.2 on this date). An upstream commit reaches an installed copy only when upstream bumps that version and `claude plugin update` runs; auto-update is off by default for this marketplace. The eval suite fetches upstream's default branch head, which can be ahead of the released version. `evals/fetch-deps.sh` prints the versions it fetched, to compare with `claude plugin list`. The Decision stands: no `sha`, no copies.

## Addendum 2026-11-10 (design follows its release tags)

`implementation` declares `{ "name": "design", "version": ">=0.7.0" }`, and a dependency with a version range installs and updates at the highest matching `design--v*` git tag on its repository. Installing `sdlc` first takes `design` from the marketplace copy, since `sdlc` declares it without a range; the first `claude plugin update design` then moves it to the tag. So an installed `design` follows Tobias's release tags, not a version bump alone. Measured with CLI 2.1.322 in fresh configs: installing `sdlc` installed `design` 0.10.1 (the default branch, `409c7db`); a following update moved it to `0.10.1-ab683bd61951` (the `design--v0.10.1` tag); installing `implementation` alone installed the tag directly, and its update reported "latest version satisfying >=0.7.0 (0.10.1, required by implementation)". The default branch is ahead of that tag on this date, and the eval suite fetches the default branch. The Decision stands: no `sha`, no copies; the range is `implementation`'s, not ours.
