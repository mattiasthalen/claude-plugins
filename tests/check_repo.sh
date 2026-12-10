#!/usr/bin/env bash
# The repository's shape once code-projects is the marketplace's one flow: the marketplace and its
# rename from sdlc; code-projects' manifest, its skills, walkthrough kit and daily triage; no trace of
# sdlc in the plugins, evals, CI, README or ignore rules; and the records that explain it. ADR bodies and the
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
code_projects_skills=(building-stories delivering-epics designing-epics making-walkthroughs planning-epics scoping-epics setting-up-projects triaging-tickets writing-usage-guides)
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
check "#99 exactly the ${#code_projects_skills[@]} skills, each SKILL.md named for its directory" exactly_the_code_projects_skills
for f in voice.py kit.js render.js scenes.html; do check "#95 the walkthrough kit has $f" test -f "$plugin_dir/skills/making-walkthroughs/scripts/$f"; done
check "#95 no jira in code-projects" bash -c 'test -d "$1" && ! grep -rli jira "$1"' _ "$plugin_dir"
check "#95 ADR-0003 is superseded" grep -q '^\*\*Status:\*\* Superseded by' docs/decisions/0003-working-documents-stay-out-of-the-repository.md
adr_indexed() { local f; f=$(ls docs/decisions/"$1"-*.md 2>/dev/null) && grep -qF "]($(basename "$f"))" docs/decisions/README.md; }
for n in 0005 0006 0007; do check "#95 ADR-$n exists and is indexed" adr_indexed "$n"; done
guide=docs/code-projects.md
check "#95 the usage guide exists" test -f "$guide"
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
check "#98 the usage guide moves sdlc installs over" grep -qF 'Existing sdlc installs move over via the marketplace rename' "$guide"
for s in designing-epics building-stories; do
  check "#100 $s names writing-usage-guides" grep -qF writing-usage-guides "$plugin_dir/skills/$s/SKILL.md"
done
check "#100 designing-epics no longer says tutorial first" lacks "$plugin_dir/skills/designing-epics/SKILL.md" -i 'tutorial first'
check "#100 writing-usage-guides loads no mattpocock-skills skill" lacks "$plugin_dir/skills/writing-usage-guides/SKILL.md" -F 'mattpocock-skills:'
# section <heading>: the guide's lines from that level-two heading up to the next one.
section() { awk -v h="## $1" '$0 == h {on = 1; print; next} on && /^## / {exit} on' "$guide"; }
opens_with_introduction() { awk 'NR > 1 && NF {print; exit}' "$guide" | grep -qv '^#'; }
mermaid_under_how_it_works() { section 'How it works' | grep -qxF '```mermaid'; }
# With no question yet (no bold question line), the section says how to ask one: file a ticket.
common_questions_says_how_to_ask() { local s; s=$(section 'Common questions'); grep -q '^\*\*.*?\*\*' <<<"$s" || grep -qi ticket <<<"$s"; }
check "#100 the usage guide names no leak check" lacks "$guide" -iE 'leak[- ]check|leak reached'
check "#100 the usage guide has no Tutorial heading" lacks "$guide" -iE '^#+ .*tutorial'
check "#100 the usage guide opens with an introduction, not a heading" opens_with_introduction
check "#100 the usage guide has a Mermaid diagram under How it works" mermaid_under_how_it_works
check "#100 the usage guide has a Common questions heading" grep -qxF '## Common questions' "$guide"
check "#100 Common questions holds a question or says how to ask one" common_questions_says_how_to_ask
# An epic ships as a stack of slices (#102, #109); the retro is reminded once (#110).
skill_md() { echo "$plugin_dir/skills/$1/SKILL.md"; }
skills_lack() { ! grep -rnH "$@" "$plugin_dir/skills" --include=SKILL.md; }
# has_line <file> <pattern>...: one line of the file matches every lowercase ERE, case ignored.
has_line() { local f=$1; shift
  awk -v pats="$(printf '%s\n' "$@")" 'BEGIN {n = split(pats, p, "\n")}
    {l = tolower($0); ok = 1; for (i = 1; i <= n; i++) if (l !~ p[i]) ok = 0; if (ok) {found = 1; exit}}
    END {exit !found}' "$f"; }
description_names() { sed -n '2,/^---$/p' "$(skill_md "$1")" | grep '^description:' | grep -qi "$2"; }
review_gate_lets_a_slice_run_long() { sed -n '/^## Review gate/,/^## /p' "$(skill_md making-walkthroughs)" | grep -i length | grep -qi slice; }
guide_section_has() { section "$1" | grep -q "${@:2}"; }
mermaid_has() { section 'How it works' | sed -n '/^```mermaid/,/^```$/p' | grep -qi "$1"; }
adr_0007_status_names_0010() { grep -m1 '^\*\*Status:\*\*' docs/decisions/0007-*.md | grep -qiE 'partly superseded by \[?ADR-0010'; }
adr_0007_row_names_0010() { grep -F '[0007](' docs/decisions/README.md | grep -qF 'ADR-0010'; }
check "#102 no skill says a story is one PR" skills_lack -iE 'one story = one PR|as one PR|a PR on its own'
check "#102 no skill puts a story key in a branch" skills_lack -F '<story-key>'
check "#102 no skill advises merging a stack bottom-up" skills_lack -iE 'merge[a-z ]*bottom[- ]up|from main after .* merges'
check "#102 delivering-epics names the slice branch" grep -qF '<epic-key>-<epic-topic>/slice-<n>' "$(skill_md delivering-epics)"
check "#102 delivering-epics names gh stack" grep -qF 'gh stack' "$(skill_md delivering-epics)"
for t in Build Walkthrough; do
  check "#102 delivering-epics titles $t threads by slice" grep -qF "\`$t (i/n) <epic>: <slice name>\`" "$(skill_md delivering-epics)"
done
check "#102 plan hands off one build per slice" grep -qi 'one build per slice' "$(skill_md delivering-epics)"
check "#102 delivering-epics: each thread owns its artifacts" grep -qi 'no thread edits an artifact' "$(skill_md delivering-epics)"
check "#102 delivering-epics sends a gap back through design and plan" has_line "$(skill_md delivering-epics)" 'gap' 'design' 'plan'
check "#102 delivering-epics freezes a built slice" grep -qi 'never move to another slice' "$(skill_md delivering-epics)"
check "#102 delivering-epics: a ready PR moves every story it closes" has_line "$(skill_md delivering-epics)" 'ready' '(each|every) stor(y|ies)'
check "#102 scoping-epics records blocked-by" grep -qiE 'blocked[- ]by' "$(skill_md scoping-epics)"
check "#102 scoping-epics never records a cycle" grep -qiE 'cycle|circular' "$(skill_md scoping-epics)"
check "#102 designing-epics captures the epic brief" grep -qF 'design/<epic>/brief.md' "$(skill_md designing-epics)"
check "#102 designing-epics answers a gap" grep -qi 'reopened for a gap' "$(skill_md designing-epics)"
check "#102 planning-epics speaks of slices in its description" description_names planning-epics slice
check "#102 planning-epics names the slice brief" grep -qF 'plan/<epic>/brief-<i>-<slice>.md' "$(skill_md planning-epics)"
check "#102 planning-epics puts each story in exactly one slice" grep -qi 'exactly one slice' "$(skill_md planning-epics)"
check "#102 planning-epics keeps a blocker below what it blocks" grep -qiE 'blocks? it|blocked[- ]by' "$(skill_md planning-epics)"
check "#102 planning-epics sends a cycle back to scope" grep -qiE 'cycle|circular' "$(skill_md planning-epics)"
check "#102 planning-epics names preconditions" grep -qi 'precondition' "$(skill_md planning-epics)"
check "#102 planning-epics keeps a built slice's stories" grep -qi 'built slice keeps its stories' "$(skill_md planning-epics)"
check "#102 building-stories speaks of a slice brief in its description" description_names building-stories 'slice brief'
check "#102 building-stories names the slice branch" grep -qF '<epic-key>-<epic-topic>/slice-<n>' "$(skill_md building-stories)"
check "#102 building-stories settles no ambiguity with the owner" lacks "$(skill_md building-stories)" -iE 'resolve (any |the )?ambiguit(y|ies) with the owner'
check "#102 building-stories reports a gap" grep -qi 'gap' "$(skill_md building-stories)"
check "#102 building-stories titles the PR for the slice" has_line "$(skill_md building-stories)" 'title' 'slice'
check "#102 building-stories' PR body closes its stories" grep -qi 'closes each' "$(skill_md building-stories)"
check "#102 building-stories: ready moves every story the PR closes" has_line "$(skill_md building-stories)" 'ready' '(each|every) stor(y|ies)'
check "#102 making-walkthroughs speaks of a slice in its description" description_names making-walkthroughs slice
check "#102 making-walkthroughs has Our slice" grep -qF '**Our slice**' "$(skill_md making-walkthroughs)"
check "#102 making-walkthroughs names walkthrough-<i>-<slice>" grep -qF 'walkthrough-<i>-<slice>' "$(skill_md making-walkthroughs)"
check "#102 the review gate lets a slice's walkthrough run past 120 s" review_gate_lets_a_slice_run_long
check "#102 the tracker setting names the epic key format" has_line "$(skill_md setting-up-projects)" '^- [*][*]tracker[*][*]' 'epic key'
for n in 0009 0010; do check "#102 ADR-$n exists and is indexed" adr_indexed "$n"; done
for f in docs/decisions/0009-each-thread-owns-its-artifacts.md docs/decisions/0010-an-epic-ships-as-a-stack-of-slices.md; do
  check "#102 $(basename "$f") has no draft comment" lacks "$f" -F '<!--'
done
check "#102 ADR-0007's status line names ADR-0010" adr_0007_status_names_0010
check "#102 ADR-0007's index row names ADR-0010" adr_0007_row_names_0010
check "#102 the lexicon has a slice entry" grep -q '^\*\*slice\*\*' docs/lexicon.md
for a in A13 A14 A15 A16; do check "#102 assumption $a is recorded" grep -qE "^\| *$a *\|" docs/assumptions.md; done
check "#102 assumptions measure issue dependencies" grep -qF 'issues/107/dependencies/blocked_by' docs/assumptions.md
check "#102 the usage guide has no <story-key>-<story-kebab>" lacks "$guide" -F '<story-key>-<story-kebab>'
check "#102 the usage guide has no one story = one PR" lacks "$guide" -i 'one story = one PR'
check "#102 the usage guide says each thread owns its artifacts" grep -qi 'owns its artifacts' "$guide"
check "#102 the usage guide names gh stack" grep -qF 'gh stack' "$guide"
check "#102 the usage guide names a slice branch" grep -qF '/slice-' "$guide"
for h in 'Answer a gap a build raised' 'Merge a stack' 'Make a walkthrough of a slice, design or PR'; do
  check "#102 the usage guide has $h" grep -qixF "### $h" "$guide"
done
check "#102 the usage guide's diagram has the gap path" mermaid_has gap
check "#102 When it fails covers a reported gap" guide_section_has 'When it fails' -i gap
check "#102 When it fails covers stories that block each other" guide_section_has 'When it fails' -i 'block each other'
check "#102 Common questions asks whether a slice is a user journey" guide_section_has 'Common questions' -i 'user journey'
check "#102 Common questions asks whether the stack is the slice" guide_section_has 'Common questions' -i 'is the stack the slice'
check "#109 building-stories names git log --merges" grep -qF 'git log --merges' "$(skill_md building-stories)"
check "#109 building-stories names git rebase --onto" grep -qF 'git rebase --onto' "$(skill_md building-stories)"
check "#109 delivering-epics names git rebase --onto" grep -qF 'git rebase --onto' "$(skill_md delivering-epics)"
check "#109 When it fails covers a merge commit in a slice" guide_section_has 'When it fails' -F 'git log --merges'
check "#110 no skill lists threads for /retro" skills_lack -iE '/retro.*(each|every) thread|\(scope, design, spikes'
check "#110 delivering-epics reminds the retro once, when every slice PR merged" has_line "$(skill_md delivering-epics)" 'retro' 'once' 'slice' 'merged'
check "#110 the retro reminder points at the coordinator chat" has_line "$(skill_md delivering-epics)" 'retro' 'coordinator chat'
check "#110 the usage guide has no /retro on each thread" lacks "$guide" -iE '/retro.*(each|every) thread'
# Re-cut 2026-12-10: gaps from builds (G2.1 to G2.5).
check "#102 CLAUDE.md lands records in the first slice PR" bash -c 'grep -qF "in the first slice PR that needs it" CLAUDE.md && grep -qF "with the slice that ships what it describes" CLAUDE.md && ! grep -qi "story PR" CLAUDE.md'
for s in delivering-epics building-stories; do
  check "#109 $s: a pushed fix reports its head before and after" has_line "$(skill_md $s)" 'head' 'before and after'
done
check "#109 the --onto rebase takes the relayed heads" grep -qF 'git rebase --onto <new-head> <old-head>' "$(skill_md building-stories)"
check "#109 no skill or guide line rebases onto <old-base>" bash -c '! grep -rnF "<old-base>" "$1/skills" "$2"' _ "$plugin_dir" "$guide"
check "#109 building-stories checks merges against origin/<base>" grep -qF 'git log --merges origin/<base>..HEAD' "$(skill_md building-stories)"
check "#109 the merge check must exit 0" has_line "$(skill_md building-stories)" 'git log --merges origin' 'exits 0'
check "#109 no skill or guide checks merges against a bare <base>" bash -c '! grep -rnF "git log --merges <base>" "$1/skills" "$2"' _ "$plugin_dir" "$guide"
check "#102 scope reviews its drafted stories with an adversarial check" has_line "$(skill_md scoping-epics)" 'review' 'adversarial'
check "#102 plan never merges stories or closes a ticket as a duplicate" skills_lack -iE 'merge any that|as a duplicate'
check "#102 plan never edits ticket content" grep -qi 'never edits ticket' "$(skill_md planning-epics)"
check "#102 no skill or guide line names slice-<i>" bash -c '! grep -rnF "slice-<i>" "$1/skills" "$2"' _ "$plugin_dir" "$guide"
check "#102 the guide sends any story change to scope, not only criteria" bash -c '! grep -qF "changes a story'"'"'s acceptance criteria" "$1"' _ "$guide"
check "#102 a re-cut that adds or removes a slice retitles threads" has_line "$(skill_md delivering-epics)" 'adds or removes a slice'
check "#102 ADR-0009 says a view rebuilt from the tracker is not an artifact" grep -qF 'triage board' docs/decisions/0009-each-thread-owns-its-artifacts.md
check "#102 the Measured record has the ready_for_review route" grep -qF 'ccr/ready_for_review' docs/assumptions.md
# Setup leaves one source per rule (#106, #107); a plugin update suggests a setup re-run (#108).
setup_md=$(skill_md setting-up-projects)
map_md=$(skill_md delivering-epics)
# subsection <heading ERE>: the guide's level-three section whose lowercased heading matches.
subsection() { awk -v h="$1" 'on && /^##/ {exit} !on && /^### / && tolower($0) ~ h {on = 1} on' "$guide"; }
subsection_has() { has_line <(subsection "$1") "${@:2}"; }
guide_section_has_line() { has_line <(section "$1") "${@:2}"; }
sorts_into_the_three_fates() { local f; for f in covered moved kept; do grep -qiw "$f" "$setup_md" || return 1; done; }
block_template() { sed -n '/^## Block/,$p' "$setup_md" | sed -n '/^```markdown/,/^```$/p'; }
# The version line is the first non-blank line after the pointer line.
version_line_under_pointer() { block_template | awk '/^Coordinator: load/ {on = 1; next} on && NF {print; exit}' | grep -qxF 'Set up with code-projects <version>.'; }
assumptions_measured_has() { has_line <(sed -n '/^## Measured/,$p' docs/assumptions.md) "$@"; }
check "#99 code-projects is 0.5.0" jq -e '.version == "0.5.0"' "$code_projects_manifest"
check "#106 setting-up-projects reads project memory" has_line "$setup_md" 'read' 'project memory'
check "#106 setting-up-projects reads the owner's preferences" has_line "$setup_md" 'read' 'pref'
check "#106 setting-up-projects asks the owner to paste prefs it can't see" has_line "$setup_md" 'paste' 'pref'
check "#106 setting-up-projects sorts each line covered, moved or kept" sorts_into_the_three_fates
check "#106 a covered line names the plugin's skill" has_line "$setup_md" 'covered' 'skill' 'name'
check "#106 a moved line names the block's rule" has_line "$setup_md" 'moved' 'block' 'rule'
check "#106 covered is judged against the installed skills" has_line "$setup_md" 'covered' 'install'
check "#106 a fresh reviewer subagent checks the sort" has_line "$setup_md" 'fresh' 'reviewer' 'subagent'
check "#106 each finding goes to a fresh adversarial subagent" has_line "$setup_md" 'fresh' 'adversarial' 'subagent'
check "#106 the reviewer is not given setup's reasoning" has_line "$setup_md" '(reviewer|subagent)' '(not|without|never|withh[oe]ld)[a-z ]*reasoning'
check "#106 only confirmed findings change the sort" has_line "$setup_md" 'only confirmed' 'finding'
check "#106 the proposal shows each line's source and fate" has_line "$setup_md" 'source' 'fate'
check "#106 memory lines whose rule moved are listed also in memory and stay" has_line "$setup_md" 'also in memory' '(stay|remain|left|kept)'
check "#106 setting-up-projects never edits project memory" has_line "$setup_md" '(never|not|nor) [a-z ]*(edit|chang|writ|touch)' 'memory'
check "#106 the owner gives one yes" has_line "$setup_md" '(one|single) yes'
check "#106 nothing asks for a second approval" has_line "$setup_md" '(no|never|nothing|without)' '(second|another|further|separate)' '(approv|yes|confirm|ask)'
check "#106 the coordinator removes the superseded instruction lines" has_line "$setup_md" 'supersed' 'coordinator' '(remov|delet|retir)[a-z]* (those|the superseded)'
check "#106 the owner gets the prefs lines to remove himself" has_line "$setup_md" 'pref' 'remov' '(himself|owner|yourself)'
check "#106 the owner says no: nothing is written, setup revises" has_line "$setup_md" '(says no|say no|answers no|declin|reject|turns? down)' 'nothing' '(writ|revis)'
check "#107 a re-run sorts each existing block rule" has_line "$setup_md" 're-?run' 'rule' '(sort|covered)'
check "#107 a block rule the plugin now covers is retired" has_line "$setup_md" 'covered block rule' '(retire|left out|leaves?|drop|remov)'
check "#108 the Block template holds Set up with code-projects <version>. under the pointer line" version_line_under_pointer
check "#108 the version line takes the installed version" has_line "$setup_md" 'set up with code-projects|version' 'install'
check "#106 delivering-epics: memory contradicting the block or a skill" has_line "$map_md" 'memory' '(contradict|conflict)'
check "#106 delivering-epics: the thread asks the owner which wins" has_line "$map_md" 'ask' 'which wins'
check "#106 delivering-epics: memory repeating a block rule is no conflict" has_line "$map_md" 'memory' 'repeat' 'no conflict'
check "#108 the nudge compares versions part by part as numbers" has_line "$map_md" 'version' 'number'
check "#106 delivering-epics: follow neither until the owner answers" has_line "$map_md" 'neither' 'until'
check "#108 delivering-epics nudges a setup re-run" has_line "$map_md" 'nudge' 're-?run' 'setup'
check "#108 the nudge comes after a thread resolves" has_line "$map_md" 'resolv' '(nudge|version)'
check "#108 the installed version is read from plugin.json" has_line "$map_md" 'install' 'plugin[.]json'
check "#108 the nudge compares with the block's Set up with code-projects line" grep -qF 'Set up with code-projects' "$map_md"
check "#108 a newer installed version, or none recorded, nudges" has_line "$map_md" 'newer' '(none|no version|no (such )?line|missing|without|not recorded)'
check "#108 an installed version older or equal brings no nudge" has_line "$map_md" '(older|equal)' 'no nudge'
check "#108 the nudge names both versions" has_line "$map_md" 'both' 'version'
check "#108 at most one nudge an hour, judged from the coordinator's own chat" has_line "$map_md" 'nudge' 'hour' 'chat'
check "#108 the nudge never holds or delays a thread" has_line "$map_md" 'nudge' '(never|not) (hold|delay)s?' 'thread'
check "#108 nothing about the nudge is stored" has_line "$map_md" '(nothing|never|no state)' '(stored|store|saved|persist)'
check "#108 assumptions measure the installed version in plugin.json" assumptions_measured_has '2026-12-09' 'install' 'version' 'plugin[.]json'
check "#106 the usage guide's setup heading covers a re-run" grep -qiE '^### Set up a project.*re-?run' "$guide"
check "#106 the setup section shows each line's source and fate" subsection_has '^### set up a project' 'source' '(fate|covered|kept|moved)'
check "#106 the setup section names also in memory" subsection_has '^### set up a project' 'also in memory'
check "#106 the setup section asks one yes" subsection_has '^### set up a project' '(one|single) yes|yes,? once'
check "#106 the setup section leaves the prefs lines for you to remove" subsection_has '^### set up a project' 'pref' 'remov'
check "#108 the usage guide has Re-run setup after a plugin update" grep -qixF '### Re-run setup after a plugin update' "$guide"
check "#108 re-run after an update covers the nudge" subsection_has '^### re-run setup after a plugin update' 'nudge'
check "#108 re-run after an update says once an hour" subsection_has '^### re-run setup after a plugin update' 'hour'
check "#106 How it works places a rule in the plugin, the block or memory" guide_section_has_line 'How it works' 'memory' '(block|rule)'
check "#106 How it works: a memory conflict is asked, never silent" guide_section_has_line 'How it works' 'memory' '(ask|which wins|silent)'
check "#108 When it fails covers the coordinator nudging a re-run: a newer install or no recorded version" guide_section_has_line 'When it fails' 'nudg' 're-?run' '(newer|no version|not recorded|none|no such line)'
check "#106 When it fails covers which rule wins, memory or the block" guide_section_has_line 'When it fails' 'which (rule )?wins' 'memory'
check "#106 It's working if no rule is both in the block and outside it, nor in the block and an installed skill" guide_section_has_line "It's working if" 'rule' 'block' '(both|outside|twice)' '(install|skill)'
check "#106 It's working if lets kept and also-in-memory lines stay" guide_section_has_line "It's working if" 'kept' 'also in memory'
check "#106 setting-up-projects: no rule both in the block and outside it, nor in the block and an installed skill" has_line "$setup_md" 'block' '(outside|elsewhere|rest of|other)' '(both|nor)[^.;]*block[^.;]*installed skill'
check "#106 setting-up-projects: kept and also-in-memory lines stay where they are" has_line "$setup_md" 'kept' 'also in memory' '(stay|remain|where)'
check "#106 setting-up-projects lists your-call lines, each with a suggested fate" has_line "$setup_md" 'your call' 'suggest' 'fate'
check "#106 the owner's one reply settles the your-call lines" has_line "$setup_md" '(one|single|his) (reply|yes|answer)' 'settle'
check "#106 the reviewer and adversarial checks never overrule the owner's answer" has_line "$setup_md" '(never|not|no|cannot|can.t)[a-z ]*(overrul|overrid|chang)' '(answer|reply|call|choice)'
check "#106 your-call lines are only lines no installed skill covers" has_line "$setup_md" 'your call' '(no installed skill covers|not covered|uncovered)'
check "#106 an answer that breaks the bar is exempt, like a kept line, and written" has_line "$setup_md" 'exempt' 'kept' 'writ'
write_step() { sed -n '/^6\. \*\*Write/p' "$setup_md"; }
check "#106 setup never re-proposes over a broken bar" bash -c '! grep -qiE "propose[a-z ]*again|sort is wrong" <<<"$1"' _ "$(write_step)"
check "#106 the sort checks the bar on the proposed block, interview rules included" has_line "$setup_md" 'bar' 'interview'
check "#106 a line whose rule goes into the block is moved, never kept" has_line "$setup_md" 'moved' 'never kept'
check "#106 the sort splits a line that holds several rules" has_line "$setup_md" 'split' 'rule'
check "#107 setting-up-projects names the (owner's call) tag" grep -qF "(owner's call)" "$setup_md"
check "#107 a re-run keeps tagged lines and never sorts them as covered" has_line "$setup_md" "owner.s call" 're-?run' 'never sorted as covered'
check "#107 a re-run suggests a your-call line where it stands now" has_line "$setup_md" 'your call' 'where it stands'
check "#108 A17 names the account marketplace's sync" has_line docs/assumptions.md '^\| *a17 *\|' 'account marketplace'
check "#108 A19 names a stale coordinator as the likely, silent failure" has_line docs/assumptions.md '^\| *a19 *\|' 'stale coordinator' 'silent'
check "#108 assumptions measure a thread reading plugin.json and the chat's created_at" assumptions_measured_has '2026-12-10' 'plugin[.]json' 'created_at'
check "#106 the setup section names your call" subsection_has '^### set up a project' 'your call'
for a in A17 A18 A19; do check "#108 assumption $a is recorded" grep -qE "^\| *$a *\|" docs/assumptions.md; done
check "#108 Update the plugin: a synced install follows the default branch, per session" subsection_has '^### update the plugin' '(sync|claude[.]ai)' 'default branch' 'session'
check "#108 Update the plugin: claude plugin update does not reach a synced install" subsection_has '^### update the plugin' 'claude plugin update' '(not|n.t|never)[a-z ]*reach'
# A daily Triage thread keeps owner tickets in step with their PRs (#99).
triage_md=$(skill_md triaging-tickets)
triage_has() { has_line "$triage_md" "$@"; }
# The daily report: the list under the full triage step, up to the step's Done line.
report_has() { has_line <(awk '/\*\*Full triage\*\*/ {on = 1; next} on && /\*\*Done:\*\*/ {exit} on && /^ *- /' "$triage_md") "$@"; }
check "#99 triaging-tickets' description names the Triage <date> thread" description_names triaging-tickets 'Triage <date>'
check "#99 triaging-tickets names no tracker product or status" lacks "$triage_md" -iE 'github|jira|linear|status:'
check "#99 triage covers only owner tickets" triage_has 'only' '(owner tickets?|assigned to the owner)'
check "#99 a PR matches a ticket its body closes" triage_has 'match' 'body' 'clos'
check "#99 a PR matches a ticket its title names" triage_has 'match' 'title' '(name|key)'
check "#99 the morning full triage runs at the setting's start time" triage_has 'full triage' 'start'
check "#99 triage runs in the setting's time zone" triage_has 'zone'
for s in 'open count|count by status' 'change since yesterday' 'ready for review' 'in progress' 'blocked' 'paused' 'bugs waiting' \
  'stale' 'three weeks|3 weeks|21 days' 'since yesterday' 'synced' 'proposed moves' 'today' 'board link'; do
  check "#99 the daily report has $s" report_has "$s"
done
check "#99 an empty report section is dropped" triage_has '(drop|omit|left out|leave out|skip)' 'empty'
check "#99 hourly checks run within the setting's hours" triage_has 'hourly' 'hours'
check "#99 the hourly wakes come from one recurring scheduled task" triage_has 'recurring' 'schedul'
check "#99 triage states the owner asked for the hourly wakes" triage_has 'owner' 'ask' '(hour|wake)'
check "#99 a check posts only when an owner ticket or matching PR changed" triage_has 'when an owner ticket or a matching pr changed' 'post'
check "#99 no change: no post" triage_has '(no change|nothing changed|unchanged)' '(no post|posts? nothing|nothing is posted)'
check "#99 no change: the board is untouched" triage_has '(no change|nothing changed|unchanged)' 'board' '(untouched|as is|leave|unchanged|not)'
check "#99 an open non-draft PR moves its ticket to review automatically" triage_has 'non-draft' 'review' 'automatic'
check "#99 a draft PR leaves its ticket" triage_has '(^|[^-])draft' 'leave'
check "#99 a ticket moved out of review with its PR open: flag the PR" triage_has 'out of review' 'flag'
check "#99 a ticket moved out of review with its PR open is not flipped" triage_has 'out of review' "(don.t|not|never|leave)"
check "#99 a merged PR: propose Done" triage_has 'merged' 'propos' 'done'
check "#99 work done without a PR in a resolved thread or the project chat: propose done" triage_has 'without a pr' 'resolved thread' 'project chat' 'propose'
check "#99 a ticket in review with no PR is flagged" triage_has 'review' '(no|without a) pr' 'flag'
check "#99 blocked or paused is moved by the thread where the owner says it" triage_has 'blocked' 'paused' 'thread'
check "#99 a proposed move applies only on the owner's go" triage_has 'propos' 'only' 'go([^a-z]|$)'
check "#99 an unanswered proposed move is proposed again next day" triage_has 'answer' '(again|next day)'
check "#99 the board is refreshed when something changed" triage_has 'board' '(updat|refresh)' 'chang'
check "#99 the board lives at the setting's board location" triage_has 'board' 'location'
check "#99 the board is a view rebuilt from the tracker, which any Triage thread may refresh" triage_has 'board' 'view' 'rebuil' 'tracker'
check "#99 the board shows the owner's active tickets with their PRs" triage_has 'board' 'active tickets' 'pr'
check "#99 the first Triage thread creates the board when none exists" triage_has 'board' '(none exists|no board)' 'creat'
check "#99 triage reads keys, statuses and hours from the tracker and triage settings" triage_has 'tracker' 'triage' 'setting'
check "#99 a ticket's status is not an artifact" triage_has 'status' 'artifact'
check "#99 with the triage setting unset no triage runs" triage_has 'triage setting unset' 'no triage runs'
check "#99 a thread that stopped waking is told to the owner in the report" triage_has 'stopped waking' 'report' 'owner'
check "#99 a thread that stopped waking is not reported as a gap" lacks "$triage_md" -iE 'stop(ped|s) waking.*gap|gap.*stop(ped|s) waking'
check "#99 the stopped-waking report reads the task's last run" triage_has 'stopped waking' 'last run'
check "#99 the review sync row moves only an open ticket" triage_has '^[|] open non-draft pr matching' 'open ticket'
check "#99 a missed wake is read from what the scheduler shows, not a run history" lacks "$triage_md" -iE 'run list|compare its runs'
check "#99 yesterday's task still listed means its thread stopped waking" triage_has "yesterday's task" 'still listed' 'stopped waking'
check "#99 the hourly check compares with the state after the last check's own moves" triage_has 'compare' 'after its own moves'
check "#99 a PR matches by the closing line in its body text, not a link the tracker records" triage_has 'body text' '(link|record)'
check "#99 the task's date is today's in the triage setting's time zone" triage_has "today.s day of month and month in the triage setting.s time zone"
check "#99 the full triage deletes every leftover task from an earlier day" triage_has 'delete' '(every|any)' 'earlier'
check "#99 the review sync row leaves blocked and paused tickets" triage_has '^[|] open non-draft pr matching' 'blocked' 'paused'
check "#99 a merged PR proposes Done only for a ticket not yet done" triage_has '^[|] merged pr' 'not yet done'
check "#99 a declined move is not proposed again until its ticket or PR changes" triage_has 'declin' 'not proposed again'
check "#99 the daily report has a Flags section" report_has '^ *- flags'
check "#99 flags no longer sit under proposed moves" bash -c '! awk "/[*][*]Full triage[*][*]/,/[*][*]Done:/" "$1" | grep -i "proposed moves" | grep -qi flag' _ "$triage_md"
check "#99 bugs waiting only when the tracker setting names a bug type" report_has 'bugs waiting' 'bug type'
check "#99 stale means no update for over three weeks" report_has 'stale' 'no update'
check "#99 triage names no coordinator's news" lacks "$triage_md" -iF "coordinator's news"
check "#99 the full triage reads resolved threads and the project chat since its last run" triage_has 'resolved threads' 'project chat' 'since' 'last run'
check "#99 triage names no done status of its own" lacks "$triage_md" -E '\bDone\b($|[^:*])'
check "#99 the owner's move wins over every sync row" triage_has "owner.s move" 'wins'
check "#99 a stale PR is flagged once" triage_has 'stale pr' 'once'
check "#99 a move commented moved on the owner's word counts as his" triage_has "moved on the owner.s word" '(count|his move)'
check "#99 the first hourly wake during the full triage is skipped" triage_has 'first hourly wake' 'skip'
check "#99 <date> is ISO YYYY-MM-DD in the setting's time zone" triage_has 'yyyy-mm-dd' 'zone'
check "#99 triage takes in-progress and done statuses and the won't-do recipe from the tracker setting" triage_has 'in-progress' 'done' "won.t-do" 'tracker setting'
check "#99 the coordinator creates its recurring morning task when the triage setting is written" has_line "$map_md" 'triage setting' 'written' 'recurring' 'start time'
check "#99 project rules may be tagged triage, and all binds Triage threads" has_line "$map_md" 'tagged' '`triage`' '`?all`?' 'triage threads'
check "#99 with the triage setting unset no triage runs, and the coordinator asks the owner" has_line "$map_md" 'unset' 'no triage runs' 'ask'
check "#99 Tracker sync: a move on the owner's word is commented so" has_line <(sed -n '/^## Tracker sync/,/^## /p' "$map_md") "moved on the owner.s word"
check "#99 the tracker setting names in-progress and done statuses, the won't-do recipe and an optional bug type" has_line "$setup_md" '^- [*][*]tracker[*][*]' 'in-progress' 'done' "won.t-do" 'bug type'
check "#99 project rules may be tagged triage in setup" has_line "$setup_md" 'tag' '`triage`'
check "#99 the Block template's pointer line names stage work or triage" grep -qxF 'Coordinator: load `code-projects:delivering-epics` when coordinating stage work or triage' "$setup_md"
check "#99 the usage guide's pointer line names stage work or triage" grep -qF 'when coordinating stage work or triage' "$guide"
check "#99 the usage guide has no pointer line ending at stage work" lacks "$guide" -E 'when coordinating stage work$'
check "#99 Before you start names the tracker's in-progress and done statuses, won't-do recipe and bug type" guide_section_has_line 'Before you start' 'in-progress' 'done' "won.t-do" 'bug type'
check "#99 How it works says the board is a view" guide_section_has_line 'How it works' 'board' 'view'
check "#99 assumption A20 is Standing" bash -c "sed -n '/^## Standing/,/^## Measured/p' docs/assumptions.md | grep -qE '^\| *A20 *\|'"
check "#99 assumptions measure the hourly-wake spike" assumptions_measured_has '2026-12-10' 'hourly-wake spike' 'last run'
check "#99 the hourly check deletes the task on the day's last check" has_line <(awk '/[*][*]Hourly check[*][*]/,/[*][*]Done:/' "$triage_md") 'last check' 'delete'
check "#99 the out-of-review row needs a non-draft PR" triage_has 'out of review while its non-draft pr is open'
check "#99 a Triage thread stays open; the coordinator resolves it the next morning" triage_has '(stay|leave)' 'open' 'coordinator' 'resolv'
check "#99 a changed triage setting replaces the coordinator's morning task" has_line "$map_md" '(chang|rewrit|written again)' 'delet' 'morning task'
check "#99 a removed triage setting deletes the morning task" has_line "$map_md" 'remov' 'delet' 'morning task'
check "#99 the coordinator starts no second Triage <date> for a date that has one" has_line "$map_md" 'triage <date>' 'already' '(exists|has one)'
check "#99 the morning task's prompt says what the wake does" has_line "$map_md" 'prompt' 'triage <date>' 'resolv'
check "#99 a declined move and a raised stale-PR flag are recorded on the ticket" triage_has 'declin' 'flag' 'comment' 'ticket'
check "#99 the full triage reads those comments before proposing or flagging" triage_has 'comment' 'before' '(propos|flag)'
check "#99 booking takes only the check hours still ahead, and none books nothing" triage_has 'check hours' '(still ahead|after now|left today)' 'book nothing'
check "#99 a skipped wake that is the day's last still deletes the task" triage_has 'skip' 'last' 'delete'
check "#99 a wake that fired while the full triage ran is skipped" triage_has 'fired while the full triage ran' 'skip'
check "#99 the first full triage reads from yesterday's start time" triage_has 'no earlier full triage|first full triage' 'since'
check "#99 a title names the ticket's key as a whole key" triage_has 'title' 'whole key'
check "#99 applying approved moves has a Done line" has_line <(grep -F 'Apply approved moves' "$triage_md") '[*][*]done:[*][*]'
check "#99 skills cite no repository assumption id" bash -c '! grep -nE "\bA[0-9]{1,2}\b" "$1" "$2"' _ "$triage_md" "$map_md"
check "#99 It's working if: the review move keeps its conditions" guide_section_has_line "It's working if" 'non-draft' '(blocked|paused|moved it out)'
check "#99 delivering-epics names Triage <date>" grep -qF 'Triage <date>' "$map_md"
check "#99 delivering-epics names triaging-tickets" grep -qF triaging-tickets "$map_md"
check "#99 delivering-epics places triage beside the stages, not as one" has_line "$map_md" 'triage' '(not a stage|beside|outside|alongside)'
check "#99 delivering-epics lists the triage setting" has_line "$map_md" 'project settings' 'triage'
check "#99 the coordinator starts Triage each morning" has_line "$map_md" 'start' 'triage' '(each|every) morning'
check "#99 the coordinator starts Triage at the setting's start time" has_line "$map_md" 'triage' 'start time'
check "#99 Triage runs on weekends too" has_line "$map_md" 'triage|morning' 'weekend'
check "#99 the coordinator resolves the previous day's Triage" has_line "$map_md" 'resolv' '(previous|yesterday)'
for t in 'start time' 'check hours' 'zone' 'board location'; do
  check "#99 the triage setting names $t" has_line "$setup_md" '^- [*][*]triage[*][*]' "$t"
done
a12_is_standing() { sed -n '/^## Standing/,/^## Measured/p' docs/assumptions.md | grep -qE '^\| *A12 *\|'; }
check "#99 assumption A12 is Standing" a12_is_standing
check "#99 assumptions measure no direct tracker or GitHub access from the coordinator" \
  assumptions_measured_has '2026-12-10' 'coordinator' 'no direct tracker or github access' 'in a thread'
check "#99 Before you start names the triage setting" guide_section_has 'Before you start' -i triage
check "#99 the usage guide has Read the daily triage and approve proposed moves" grep -qixF '### Read the daily triage and approve proposed moves' "$guide"
check "#99 the usage guide's diagram has the daily Triage thread" mermaid_has triage
check "#99 the usage guide's skill table names triaging-tickets" guide_section_has 'How it works' -F '`triaging-tickets`'
check "#99 When it fails covers No morning triage report: not started, or the setting unset" guide_section_has_line 'When it fails' 'no morning triage report' 'unset'
check "#99 When it fails covers Nothing after the morning report: nothing changed" guide_section_has_line 'When it fails' 'nothing after the morning report' 'nothing changed'
check "#99 It's working if a new Triage <date> thread appears every morning" guide_section_has_line "It's working if" 'triage <date>' 'morning'
check "#99 It's working if quiet hours stay quiet" guide_section_has_line "It's working if" 'quiet'
exit $failed
