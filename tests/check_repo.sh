#!/usr/bin/env bash
# The repository's shape: the marketplace; sdlc's manifest and skills, nothing of the old sdlc;
# code-projects' manifest, seven skills and walkthrough kit, and the records that explain it.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
failed=0
check() { local name="$1" out; shift
  if out=$("$@" 2>&1); then echo "ok   $name"; else echo "FAIL $name"; echo "$out" | sed 's/^/     /'; failed=1; fi; }
market=.claude-plugin/marketplace.json
manifest=plugins/sdlc/.claude-plugin/plugin.json
listed_unpinned() { jq -e --arg n "$1" '[.plugins[] | select(.name == $n and (.source | type == "object") and (.source.sha == null))] | length == 1' "$market"; }

check "AC17 marketplace validates" claude plugin validate --strict .
check "AC17 sdlc validates" claude plugin validate --strict plugins/sdlc
# validate reads only local files; an upstream entry's repo or path is first fetched on install.
installs_with_dependencies() {
  local home status; home=$(mktemp -d)
  HOME=$home CLAUDE_CONFIG_DIR=$home claude plugin marketplace add "$PWD" >/dev/null &&
    HOME=$home CLAUDE_CONFIG_DIR=$home claude plugin install "$1@mattiasthalen" | grep -q "3 dependencies"
  status=$?; rm -rf "$home"; return $status
}
check "AC17 sdlc installs with its three dependencies" installs_with_dependencies sdlc
check "AC18 sdlc is listed from its directory" jq -e '.plugins[] | select(.name == "sdlc" and .source == "./plugins/sdlc")' "$market"
for p in design implementation mattpocock-skills; do check "AC18 $p is listed unpinned" listed_unpinned "$p"; done
check "AC18 sdlc depends on all three" jq -e '(.dependencies | sort) == ["design", "implementation", "mattpocock-skills"]' "$manifest"
check "#65 sdlc is 1.1.0" jq -e '.version == "1.1.0"' "$manifest"
platform_check_before_tests_first() {
  local skill=plugins/sdlc/skills/sdlc/SKILL.md
  grep -qxF '2. **Platform check.** When the capture committed decisions or assumptions, run `/implementation:review-cycle platform-reality` on those records. Done when each finding is fixed in them or I'"'"'ve decided on it.' "$skill" &&
    grep -q '^1\. \*\*Coverage\.\*\*' "$skill" && grep -q '^3\. \*\*Tests first\.\*\*' "$skill"
}
check "#65 the platform check is step 2, between Coverage and Tests first" platform_check_before_tests_first
check "AC19 no test-writer agent" test ! -e plugins/sdlc/agents
check "AC19 no stage references" test ! -e plugins/sdlc/skills/sdlc/references
check "AC19 no vendor script or manifest" test -z "$(ls scripts/vendor* 2>/dev/null)"
check "AC19 no vendor-refresh workflow" test ! -e .github/workflows/vendor-refresh.yml
check "#62 ablation starts with one run" grep -qE -- "--runs 1\b" evals/README.md
check "#62 a judged line starts with two runs" grep -qE -- "--runs 2\b" evals/README.md
check "#63 CLAUDE.md has no writing-for-agents line" bash -c 'test -f CLAUDE.md && ! grep -q writing-for-agents CLAUDE.md'
plugin_dir=plugins/code-projects
code_projects_manifest=$plugin_dir/.claude-plugin/plugin.json
code_projects_description="Mattias's way of working in Claude Code projects: set up a project, then take an epic through scope, design, plan, build and walkthrough, one thread per stage."
code_projects_skills=(building-stories delivering-epics designing-epics making-walkthroughs planning-epics scoping-epics setting-up-projects)
code_projects_validation=$(claude plugin validate --strict "$plugin_dir" 2>&1); code_projects_validated=$?
check "#95 code-projects validates" bash -c 'echo "$1"; exit "$2"' _ "$code_projects_validation" "$code_projects_validated"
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
    sed -n '2,/^---$/p' "$plugin_dir/skills/$s/SKILL.md" | grep -qxE "name: \"?$s\"?" || { echo "$s/SKILL.md is not named $s"; return 1; }
  done
}
provides_the_seven_skills() {
  local provided; provided=$(echo "$code_projects_validation" | sed -n 's/^ *> skills: code-projects://p' | sort | tr '\n' ' ')
  [ "$provided" = "${code_projects_skills[*]} " ] || { echo "provides: $provided"; return 1; }
}
check "#95 code-projects provides the seven skills" provides_the_seven_skills
check "#95 exactly the seven skills, each SKILL.md named for its directory" exactly_the_seven_skills
for f in voice.py kit.js render.js scenes.html; do check "#95 the walkthrough kit has $f" test -f "$plugin_dir/skills/making-walkthroughs/scripts/$f"; done
check "#95 no jira in code-projects" bash -c 'test -d "$1" && ! grep -rli jira "$1"' _ "$plugin_dir"
check "#95 ADR-0003 is superseded" grep -q '^\*\*Status:\*\* Superseded by' docs/decisions/0003-working-documents-stay-out-of-the-repository.md
adr_indexed() { local f; f=$(ls docs/decisions/"$1"-*.md 2>/dev/null) && test -n "$f" && grep -qF "]($(basename "$f"))" docs/decisions/README.md; }
for n in 0005 0006 0007; do check "#95 ADR-$n exists and is indexed" adr_indexed "$n"; done
check "#95 the usage guide exists" test -f docs/code-projects.md
check "the eval suite generates and its graders hold" python3 -m unittest tests/test_graders.py
exit $failed
