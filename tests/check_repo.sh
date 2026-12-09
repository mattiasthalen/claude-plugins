#!/usr/bin/env bash
# The repository's shape once code-projects is the marketplace's one flow: the marketplace and its
# rename from sdlc; code-projects' manifest, seven skills and walkthrough kit; no trace of sdlc in
# the plugins, evals, CI, README or ignore rules; and the records that explain it. ADR bodies and the
# assumptions' Measured lines keep their history, so only ADR status lines are read.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
failed=0
check() { local name="$1" out; shift
  if out=$("$@" 2>&1); then echo "ok   $name"; else echo "FAIL $name"; echo "$out" | sed 's/^/     /'; failed=1; fi; }
market=.claude-plugin/marketplace.json
listed_unpinned() { jq -e --arg n "$1" '[.plugins[] | select(.name == $n and (.source | type == "object") and (.source.sha == null))] | length == 1' "$market"; }

check "AC17 marketplace validates" claude plugin validate --strict .
# validate reads only local files; an upstream entry's repo or path is first fetched on install.
installs_with_dependencies() {
  local home status; home=$(mktemp -d)
  HOME=$home CLAUDE_CONFIG_DIR=$home claude plugin marketplace add "$PWD" >/dev/null &&
    HOME=$home CLAUDE_CONFIG_DIR=$home claude plugin install "$1@mattiasthalen" | grep -qF "(+ 3 dependencies: design, implementation, mattpocock-skills)"
  status=$?; rm -rf "$home"; return $status
}
for p in design implementation mattpocock-skills; do check "AC18 $p is listed unpinned" listed_unpinned "$p"; done
check "AC19 no vendor script or manifest" test -z "$(ls scripts/vendor* 2>/dev/null)"
check "AC19 no vendor-refresh workflow" test ! -e .github/workflows/vendor-refresh.yml
check "#62 ablation starts with one run" grep -qE -- "--runs 1\b" evals/README.md
check "#62 a judged line starts with two runs" grep -qE -- "--runs 2\b" evals/README.md
check "#63 CLAUDE.md has no writing-for-agents line" bash -c 'test -f CLAUDE.md && ! grep -q writing-for-agents CLAUDE.md'
plugin_dir=plugins/code-projects
code_projects_manifest=$plugin_dir/.claude-plugin/plugin.json
code_projects_description="Mattias's way of working in Claude Code projects: set up a project, then take an epic through scope, design, plan, build and walkthrough, one thread per stage."
code_projects_skills=(building-stories delivering-epics designing-epics making-walkthroughs planning-epics scoping-epics setting-up-projects)
check "#95 code-projects validates" claude plugin validate --strict "$plugin_dir"
check "#95 code-projects installs with its three dependencies" installs_with_dependencies code-projects
check "#95 code-projects is listed from its directory" jq -e '.plugins[] | select(.name == "code-projects" and .source == "./plugins/code-projects")' "$market"
check "#95 code-projects depends on exactly the three" jq -e '(.dependencies | sort) == ["design", "implementation", "mattpocock-skills"]' "$code_projects_manifest"
names_match() { local dir name
  for dir in plugins/*/; do name=$(basename "$dir")
    jq -e --arg d "$name" '.name == $d' "$dir/.claude-plugin/plugin.json" >/dev/null &&
      jq -e --arg d "$name" '[.plugins[] | select(.name == $d)] | length == 1' "$market" >/dev/null || { echo "$name: names differ"; return 1; }
  done
}
check "#95 each plugin's directory, plugin.json name and marketplace entry name match" names_match
check "#95 code-projects version is semver" jq -e '.version | test("^[0-9]+\\.[0-9]+\\.[0-9]+$")' "$code_projects_manifest"
check "#95 plugin.json has the description, author, repository and license" jq -e --arg d "$code_projects_description" \
  '.description == $d and .author.name == "Mattias Thalén" and .repository == "https://github.com/mattiasthalen/claude-plugins" and .license == "MIT"' "$code_projects_manifest"
check "#95 the marketplace entry has the description and category workflow" jq -e --arg d "$code_projects_description" \
  '.plugins[] | select(.name == "code-projects" and .description == $d and .category == "workflow")' "$market"
exactly_the_seven_skills() {
  local found s; found=$(ls "$plugin_dir/skills" | sort | tr '\n' ' ')
  [ "$found" = "${code_projects_skills[*]} " ] || { echo "skills found: $found"; return 1; }
  for s in "${code_projects_skills[@]}"; do
    sed -n '2,/^---$/p' "$plugin_dir/skills/$s/SKILL.md" | grep -qxE "name: (\"$s\"|$s)" || { echo "$s/SKILL.md is not named $s"; return 1; }
  done
}
check "#95 exactly the seven skills, each SKILL.md named for its directory" exactly_the_seven_skills
for f in voice.py kit.js render.js scenes.html; do check "#95 the walkthrough kit has $f" test -f "$plugin_dir/skills/making-walkthroughs/scripts/$f"; done
check "#95 no jira in code-projects" bash -c 'test -d "$1" && ! grep -rli jira "$1"' _ "$plugin_dir"
check "#95 ADR-0003 is superseded" grep -q '^\*\*Status:\*\* Superseded by' docs/decisions/0003-working-documents-stay-out-of-the-repository.md
adr_indexed() { local f; f=$(ls docs/decisions/"$1"-*.md 2>/dev/null) && grep -qF "]($(basename "$f"))" docs/decisions/README.md; }
for n in 0005 0006 0007; do check "#95 ADR-$n exists and is indexed" adr_indexed "$n"; done
check "#95 the usage guide exists" test -f docs/code-projects.md
check "#98 no sdlc plugin" test ! -e plugins/sdlc
check "#98 no sdlc eval suite" test ! -e evals/sdlc
check "#98 no grader tests" test ! -e tests/test_graders.py
check "#98 no sdlc marketplace entry" jq -e '[.plugins[] | select(.name == "sdlc")] | length == 0' "$market"
check "#98 sdlc installs are renamed to code-projects" jq -e '.renames == {"sdlc": "code-projects"}' "$market"
check "#98 mattpocock-skills' description names code-projects" \
  jq -e '.plugins[] | select(.name == "mattpocock-skills" and (.description | contains("code-projects")))' "$market"
never_names_sdlc() { test -f "$1" && ! grep -niH sdlc "$1"; }
for f in README.md .github/workflows/* .gitignore evals/README.md evals/fetch-deps.sh; do
  check "#98 $f never names sdlc" never_names_sdlc "$f"
done
check "#98 every suite's generated cases are ignored" grep -qxF 'evals/*/cases/' .gitignore
check "#98 CI does not generate eval cases" bash -c '! grep -H "Generate the eval cases" .github/workflows/*'
check "#98 README installs code-projects" grep -qxF 'claude plugin install code-projects@mattiasthalen' README.md
check "#98 evals/README.md has no sdlc suite section" bash -c 'test -f evals/README.md && ! grep -n "The sdlc suite" evals/README.md'
status_line() { grep -m1 '^\*\*Status:\*\*' docs/decisions/"$1"-*.md; }
status_is() { local line; line=$(status_line "$1") && grep -qE "$2" <<<"$line" || { echo "status: $line"; return 1; }; }
adr_ref() { printf '\\[?ADR-%s\\]?(\\([^)]*\\))?' "$1"; }
check "#98 ADR-0001 is superseded by ADR-0004 and ADR-0006" \
  status_is 0001 "^\*\*Status:\*\* Superseded by $(adr_ref 0004) and $(adr_ref 0006) \([0-9]{4}-[0-9]{2}-[0-9]{2}\)$"
check "#98 ADR-0002 is superseded by ADR-0008" \
  status_is 0002 "^\*\*Status:\*\* Superseded by $(adr_ref 0008) \([0-9]{4}-[0-9]{2}-[0-9]{2}\)$"
for n in 0004 0008; do check "#98 ADR-$n exists and is indexed" indexed "$n"; done
check "#98 the lexicon has no small change" bash -c 'test -f docs/lexicon.md && ! grep -n "^\*\*small change\*\*" docs/lexicon.md'
check "#98 assumptions A1, A2, A5, A7 and A8 are retired" bash -c 'test -f docs/assumptions.md && ! grep -nE "^\| ?A(1|2|5|7|8) ?\|" docs/assumptions.md'
check "#98 assumptions do not cite the grader tests" bash -c 'test -f docs/assumptions.md && ! grep -n "tests/test_graders.py" docs/assumptions.md'
check "#98 the usage guide moves sdlc installs over" grep -qF 'Existing sdlc installs move over via the marketplace rename.' docs/code-projects.md
exit $failed
