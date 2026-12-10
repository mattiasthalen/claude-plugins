#!/usr/bin/env bash
# The repository's shape once code-projects is the marketplace's one flow: the marketplace and its
# rename from sdlc; code-projects' manifest, eight skills and walkthrough kit; no trace of sdlc in
# the plugins, evals, CI, README or ignore rules; and the records that explain it. ADR bodies and the
# assumptions' Measured lines keep their history: no check looks for sdlc in them.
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
code_projects_skills=(building-stories delivering-epics designing-epics making-walkthroughs planning-epics scoping-epics setting-up-projects writing-usage-guides)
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
exactly_the_code_projects_skills() {
  local found s; found=$(ls "$plugin_dir/skills" | sort | tr '\n' ' ')
  [ "$found" = "${code_projects_skills[*]} " ] || { echo "skills found: $found"; return 1; }
  for s in "${code_projects_skills[@]}"; do
    sed -n '2,/^---$/p' "$plugin_dir/skills/$s/SKILL.md" | grep -qxE "name: (\"$s\"|$s)" || { echo "$s/SKILL.md is not named $s"; return 1; }
  done
}
check "#95 exactly the eight skills, each SKILL.md named for its directory" exactly_the_code_projects_skills
for f in voice.py kit.js render.js scenes.html; do check "#95 the walkthrough kit has $f" test -f "$plugin_dir/skills/making-walkthroughs/scripts/$f"; done
check "#95 no jira in code-projects" bash -c 'test -d "$1" && ! grep -rli jira "$1"' _ "$plugin_dir"
check "#95 ADR-0003 is superseded" grep -q '^\*\*Status:\*\* Superseded by' docs/decisions/0003-working-documents-stay-out-of-the-repository.md
adr_indexed() { local f; f=$(ls docs/decisions/"$1"-*.md 2>/dev/null) && grep -qF "]($(basename "$f"))" docs/decisions/README.md; }
for n in 0005 0006 0007; do check "#95 ADR-$n exists and is indexed" adr_indexed "$n"; done
check "#95 the usage guide exists" test -f docs/code-projects.md
for gone in plugins/sdlc evals/sdlc tests/test_graders.py; do check "#98 $gone is gone" test ! -e "$gone"; done
check "#98 no sdlc marketplace entry" jq -e '[.plugins[] | select(.name == "sdlc")] | length == 0' "$market"
check "#98 sdlc installs are renamed to code-projects" jq -e '.renames == {"sdlc": "code-projects"}' "$market"
check "#98 mattpocock-skills' description names code-projects" \
  jq -e '.plugins[] | select(.name == "mattpocock-skills" and (.description | contains("code-projects")))' "$market"
# lacks <file> <grep args>...: the file exists and nothing in it matches.
lacks() { local f=$1; shift; test -f "$f" && ! grep -nH "$@" "$f"; }
for f in README.md .github/workflows/* .gitignore evals/README.md evals/fetch-deps.sh; do
  check "#98 $f never names sdlc" lacks "$f" -i sdlc
done
check "#98 every suite's generated cases are ignored" grep -qxF 'evals/*/cases/' .gitignore
check "#98 README installs code-projects" grep -qxF 'claude plugin install code-projects@mattiasthalen' README.md
# superseded_by <adr> <successor>...: its status names each successor, plain or linked, then a date.
superseded_by() {
  local adr=$1 line pattern="" n; shift
  for n in "$@"; do pattern+="${pattern:+ and }\\[?ADR-$n\\]?(\\([^)]*\\))?"; done
  line=$(grep -m1 '^\*\*Status:\*\*' docs/decisions/"$adr"-*.md) && grep -qE "^\*\*Status:\*\* Superseded by $pattern \([0-9]{4}-[0-9]{2}-[0-9]{2}\)$" <<<"$line" ||
    { echo "status: $line"; return 1; }
}
check "#98 ADR-0001 is superseded by ADR-0004 and ADR-0006" superseded_by 0001 0004 0006
check "#98 ADR-0002 is superseded by ADR-0008" superseded_by 0002 0008
for n in 0004 0008; do check "#98 ADR-$n exists and is indexed" adr_indexed "$n"; done
check "#98 the lexicon has no small change" lacks docs/lexicon.md '^\*\*small change\*\*'
check "#98 assumptions A1, A2, A5, A7 and A8 are retired" lacks docs/assumptions.md -E '^\| *A(1|2|5|7|8) *\|'
check "#98 the usage guide moves sdlc installs over" grep -qF 'Existing sdlc installs move over via the marketplace rename' docs/code-projects.md
check "#100 code-projects version is 0.2.0" jq -e '.version == "0.2.0"' "$code_projects_manifest"
for s in designing-epics building-stories; do
  check "#100 $s names writing-usage-guides" grep -qF writing-usage-guides "$plugin_dir/skills/$s/SKILL.md"
done
check "#100 designing-epics no longer says tutorial first" lacks "$plugin_dir/skills/designing-epics/SKILL.md" -i 'tutorial first'
check "#100 writing-usage-guides loads no mattpocock-skills skill" lacks "$plugin_dir/skills/writing-usage-guides/SKILL.md" -F 'mattpocock-skills:'
guide=docs/code-projects.md
# section <heading>: the guide's lines from that level-two heading up to the next one.
section() { awk -v h="## $1" '$0 == h {on = 1; print; next} on && /^## / {exit} on' "$guide"; }
opens_with_introduction() { awk 'NR > 1 && NF {print; exit}' "$guide" | grep -qv '^#'; }
mermaid_under_how_it_works() { section 'How it works' | grep -qxF '```mermaid'; }
# With no question yet (no bold line), the section says how to ask one: file a ticket.
common_questions_says_how_to_ask() { local s; s=$(section 'Common questions'); grep -q '^\*\*' <<<"$s" || grep -qi ticket <<<"$s"; }
check "#100 the usage guide names no leak check" lacks "$guide" -i leak
check "#100 the usage guide has no Tutorial heading" lacks "$guide" -iE '^#+ .*tutorial'
check "#100 the usage guide opens with an introduction, not a heading" opens_with_introduction
check "#100 the usage guide has a Mermaid diagram under How it works" mermaid_under_how_it_works
check "#100 the usage guide has a Common questions heading" grep -qxF '## Common questions' "$guide"
check "#100 Common questions holds a question or says how to ask one" common_questions_says_how_to_ask
exit $failed
