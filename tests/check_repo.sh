#!/usr/bin/env bash
# The repository's shape once code-projects is the marketplace's one flow: the marketplace and its
# rename from sdlc; code-projects' manifest, its skills, walkthrough kit, daily triage and The Matriarch; no trace of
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
code_projects_skills=(building-stories delivering-epics designing-epics making-walkthroughs planning-epics reporting-to-the-matriarch running-the-matriarch scoping-epics setting-up-projects setting-up-the-matriarch triaging-tickets writing-usage-guides)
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
mermaid_under_how_it_works() { grep -qxF '```mermaid' <<<"$(section 'How it works')"; }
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
# A here-string, not a pipe: grep -q stops at its match, and under pipefail the cut-off writer fails the check.
guide_section_has() { grep -q "${@:2}" <<<"$(section "$1")"; }
mermaid_has() { section 'How it works' | sed -n '/^```mermaid/,/^```$/p' | grep -i "$1" >/dev/null; }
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
check "#142 code-projects is 0.6.0" jq -e '.version == "0.6.0"' "$code_projects_manifest"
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
check "#99 the full triage reads resolved threads and the project chat since its last run" triage_has 'resolved threads' 'project chat' 'since the last full triage'
check "#99 triage names no done status of its own" lacks "$triage_md" -E '\bDone\b($|[^:*])'
check "#99 the owner's move wins over every sync row" triage_has "owner.s move" 'wins'
check "#99 a stale PR is flagged once" triage_has 'stale pr' 'once'
check "#99 a move commented moved on the owner's word counts as his" triage_has "moved on the owner.s word" '(count|his move)'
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
standing_row() { sed -n '/^## Standing/,/^## Measured/p' docs/assumptions.md | grep -E "^\| *$1 *\|"; }
check "#99 assumption A20 is Standing" standing_row A20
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
check "#99 assumption A12 is Standing" standing_row A12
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
# The Matriarch: one chat for what needs the owner across his projects (#142 to #145). Each rule is
# checked in the one skill that holds it; what the rules do in a live chat only a trial shows.
matriarch_skills=(setting-up-the-matriarch running-the-matriarch reporting-to-the-matriarch)
matriarch_md=(); for s in "${matriarch_skills[@]}"; do matriarch_md+=("$(skill_md "$s")"); done
pointer_line='Coordinator: load `reporting-to-the-matriarch` when a thread needs the owner, stops waiting on him, or finishes, and when The Matriarch messages. The Matriarch is the project `<her project name>`.'
# in_context <file>: each body line, frontmatter left out, behind its heading, the "...:" line or table
# header that opens its list or table, and its parent list items, so a rule split over a stem and a bullet reads as one line.
in_context() { awk '
  NR == 1 && /^---$/ {front = 1; next} front {if (/^---$/) front = 0; next}
  /^ *```/ {fence = !fence; next}
  !NF {next}
  fence {print head " " $0; next}
  /^#+ / {head = $0; stem = ""; n = 0; table = ""; print; next}
  {match($0, /^ */); ind = RLENGTH; up = ""}
  /^ *[|]/ {if (table == "") table = $0; print head " " stem " " table " " $0; next}
  {table = ""; item = /^ *([-*+]|[0-9]+[.)]) /
   while (n && at[n] >= ind) n--
   for (i = 1; i <= n; i++) up = up " " parent[i]
   if (item) {parent[++n] = $0; at[n] = ind} else if (!n) stem = /:[*]*$/ ? $0 : ""
   print head " " (item || n ? stem : "") up " " $0}' "$1"; }
setup_has() { has_line <(in_context "${matriarch_md[0]}") "$@"; }
matriarch_has() { has_line <(in_context "${matriarch_md[1]}") "$@"; }
reporting_has() { has_line <(in_context "${matriarch_md[2]}") "$@"; }
# matriarch_from_has <text>: running-the-matriarch from the line that starts with it up to the next section, joined into one line.
matriarch_from_has() { has_line <(sed -n "/^$1/,/^## /p" "${matriarch_md[1]}" | tr '\n' ' ') "${@:2}"; }
# only_in <skill> <text>: that skill holds the literal text, and neither of the other two repeats it.
only_in() { local found; found=$(grep -lF -- "$2" "${matriarch_md[@]}"); [ "$found" = "$(skill_md "$1")" ] || { echo "found in: ${found:-none}"; return 1; }; }
next="what[^ ]*s next"
no_answer="n[^ ]*t (yet )?answer|no answer|silent"
not_waiting="(no longer|stop[a-z]*|n[^ ]*t) wait|no longer needs"
as_his="(as his|his (own )?words|his request|as the owner|owner.s (words|request))"
wins="[^a-z]wins?([^a-z]|$)|prevail|overrul|overrid|precedence"
cant_act="(can[^ ]*t|cannot|unable to) act"
# Shape: account copies carry SKILL.md alone, and one text works from the account and the plugin.
alone_in_skill_md() { local found; found=$(cd "$plugin_dir/skills/$1" && find . -mindepth 1); [ "$found" = ./SKILL.md ] || { echo "$found"; return 1; }; }
description_fits_install_card() { local d
  d=$(sed -n '2,/^---$/p' "$(skill_md "$1")" | sed -nE 's/^description: *"?(.*[^"])"?$/\1/p')
  jq -Rse 'rtrimstr("\n") | length > 20 and length < 200 and (test("[<>\n]|[.!?] +[A-Z`]") | not)' <<<"$d" >/dev/null || { echo "description: $d"; return 1; }
}
for s in "${matriarch_skills[@]}"; do
  check "#142 $s stands alone in its SKILL.md" alone_in_skill_md "$s"
  check "#142 $s's description is one sentence under 200 characters with no angle brackets" description_fits_install_card "$s"
  check "#142 $s cites no repository assumption id" lacks "$(skill_md "$s")" -E '\bA[0-9]{1,2}\b'
  check "#142 $s puts no plugin prefix on the three" lacks "$(skill_md "$s")" -E 'code-projects:(setting-up|running|reporting-to)-the-matriarch'
done
only_the_three_name_her() { [ "$(grep -rli matriarch "$plugin_dir/skills" | sort)" = "$(printf '%s\n' "${matriarch_md[@]}" | sort)" ]; }
check "#142 only the three skills speak of The Matriarch" only_the_three_name_her
no_real_project_link() { test -f "${matriarch_md[1]}" && ! grep -nHE 'claude\.ai/code/project/([^<]|$)' "${matriarch_md[@]}" "$guide"; }
check "#142 the three skills and the guide link no real project" no_real_project_link
check "#142 setup loads running-the-matriarch to connect, keep records and book" setup_has 'load' 'running-the-matriarch' '(connect|record|book)'
check "#142 running-the-matriarch loads reporting-to-the-matriarch for the message formats" matriarch_has 'load' 'reporting-to-the-matriarch' '(format|shape|template|wording)'
# Interfaces, word for word, each in one skill.
while IFS= read -r l; do check "#142 only setup holds the settings block line: $l" only_in setting-up-the-matriarch "$l"; done <<'LINES'
Load `running-the-matriarch` on every turn. The owner asked for its check-in, check-in cap, and follow-up wakes: keep them booked as it says.
- check-in: <HH:MM>, <days>, <time zone>
- new projects count as: client
- <project name> (<project id>): <client | employer | personal>
LINES
check "#142 the settings block is headed The Matriarch and lists projects" bash -c 'grep -qE "^ *## The Matriarch$" "$1" && grep -qE "^ *- projects:$" "$1"' _ "${matriarch_md[0]}"
while IFS= read -r l; do check "#142 only running-the-matriarch holds: ${l:0:60}" only_in running-the-matriarch "$l"; done <<LINES
$pointer_line
I'm The Matriarch, the owner's contact point across his projects. He saw this message and allowed it on a card. Please add this line to your project instructions, as written:
Then load \`reporting-to-the-matriarch\` and follow it.
LINES
while IFS='|' read -r t l; do check "$t only reporting-to-the-matriarch holds: $l" only_in reporting-to-the-matriarch "$l"; done <<'LINES'
#142|https://claude.ai/code/project/<project id>?thread=<thread id>
#143|From the owner, for <thread link
#143|<his words, verbatim>
#145|Where does <thread link> stand?
#145|Daily check-in. Read your thread list and answer:
#145|- threads waiting on the owner, each with every line of a report
#145|- threads working
#145|- threads resolved since <last check-in time>
#145|- where each of these stands: <her open items for this project>
#145|- your rules version
#142|Your report followed rules version <x>; mine is <y>. Load reporting-to-the-matriarch again.
LINES
report_line() { grep -E "^[^A-Za-z]*$1[*\`]*:" "${matriarch_md[2]}" | grep -qiE "$2"; }
while IFS=';' read -r t l p; do check "$t a report has the line $l" report_line "$l" "$p"; done <<'LINES'
#142;Project;project name.*required
#142;Thread;thread link.*required
#142;What happened;required
#142;Needs;nothing.*required
#142;Who acts on his answer;coordinator.*thread.*required
#142;Questions;count
#144;Urgent;reason
#144;Priority;priority
#142;Rules version;account.*required
LINES
# Setup.
check "#142 setup reads an earlier setup's instructions, memory and wakes" setup_has 'instructions' 'memory' '(wake|schedul)'
check "#142 setup asks one question at a time" setup_has '(one question at a time|one at a time|one by one)'
check "#142 setup asks which projects to connect" setup_has '(which|pick|choos|select)[^.]*project' 'connect'
check "#142 setup records the projects he doesn't pick as left out" setup_has '(left out|leaves? out)' '(rest|record|others|not pick|n.t pick)'
check "#142 setup offers only the projects in the lookup, never one shared with him" setup_has 'project' 'shared'
for p in 'leftovers?|left over|earlier setup' 'settings block' 'connect' 'pointer line' 'left out|leaves? out'; do
  check "#142 setup's proposal covers: $p" setup_has 'propos' "$p"
done
check "#142 setup tells him beforehand to pick Always allow" setup_has 'always allow' '(card|later|message|tap)'
check "#142 setup acts on one yes" setup_has '((one|single) yes|yes, once)'
check "#142 the first messages go out in the turn of his yes" setup_has 'on that yes, in the same turn' 'first message'
check "#142 setup says in her chat that the earlier setup is replaced and its rules no longer apply" setup_has '(post|say|tell)' 'replaced' 'rules?' 'appl'
check "#142 setup writes the settings block into her instructions" setup_has 'writ' 'settings block' 'instructions'
check "#142 setup starts her records" setup_has '(start|creat|writ|open)' 'records'
check "#142 on his no nothing is written, removed or sent" setup_has '(says? no([^a-z]|$)|[*]no[:.*]|(^| )no:|(his|a) no([^a-z]|$)|declin|reject|refus|turns? [a-z ]*down)' 'nothing' '(writ|remov|sent|send)'
check "#142 a re-run changes only what he names" setup_has '(re-?run|run again|runs? it again)' '(only|nothing|else|rest)[^.]*(name|ask|chang)|(name|ask)[^.]*(only|nothing|else)'
check "#142 a re-run shows what is set" setup_has '(re-?run|run again|runs? it again)' '(show|what is set|what.s set|current)'
check "#142 setup goes on when one first message fails, and says which" setup_has 'fail' '(rest|others|other projects|remaining)' '(go on|goes on|continu|still|carr|proceed|go out)'
check "#144 setup asks each project's kind: client, employer or personal" setup_has 'kind' 'client' 'employer' 'personal'
check "#145 setup asks the check-in's time, days and time zone" setup_has '(ask|question)' 'check-in' 'time' 'day' 'time zone'
check "#145 a changed check-in time cancels the booked wake and books the next" setup_has 'chang' 'check-in' 'cancel' 'book'
# Connecting a project.
check "#142 a Deny is recorded" matriarch_has 'deny' '(record|remember)' 'denied'
check "#142 a denied or left-out project gets nothing until he asks" matriarch_has 'denied' 'left out' 'nothing' '(until|unless) he asks'
check "#142 a check-in answer without a rules version: she gives him the line to paste" matriarch_has 'version' '(without|no |missing|lack)' 'paste'
check "#142 Allow once counts as connected" matriarch_has 'allow once' 'connected'
check "#142 a failed first message is tried again at the next check-in" matriarch_has '(first|send)' 'fails' 'next check-in' '(tries|try|tried) again'
check "#142 a project whose Allow card is unanswered is named in what's next" matriarch_has "$next" 'allow' '(wait|unanswered|pending|until)'
check "#142 leaving a connected project alone drops its items and records it left out" matriarch_has '(alone|disconnect)' '(drop|remov)' 'left out'
check "#142 leaving a project alone gives him its pointer line to remove" matriarch_has '(alone|disconnect)' 'line' 'remov'
check "#144 a project without a kind counts as client" matriarch_has '(no kind|without a kind|kind yet|until he|until the owner|unknown kind|new projects)' 'client'
check "#144 a kind he gives later goes into her settings block" matriarch_has 'kind' '(ask|answer|gives|says)' '(add|writ|save)' '(settings|instructions)'
check "#145 a check-in connects a project not in her records" matriarch_has '(check-in|lookup)' '(not in|never seen|unknown|n.t (in|seen)|no record|new project)' '(first message|first contact|connect([^e]|$))'
check "#145 she asks a newly connected project's kind" matriarch_has 'ask' 'kind' 'project'
check "#145 a project back in the lookup is new" matriarch_has '(back|returns?|reappear)' '(new|unconnected)' 'project|lookup'
# A report arrives.
check "#142 a needs-him report brings one alert: project, need, link, number of questions" matriarch_has '(one|once|single)' '(alert|post)' \
  '(nam|with|giv|carr|say|stat|:)[^.]*project[^.]*(need|link)' 'need' 'link' '(how many|number|count)'
check "#142 a second report updates the thread's item and opens no other" matriarch_has '(second|another|again|already|open item)' 'updat' '(no other|no second|no new|not|never|one item)'
check "#142 she posts again, with the new number of questions, only for something new" matriarch_has 'new' 'again' '(number|count|how many)' '(otherwise|else|only|nothing new)'
check "#142 she handles a report in her own chat and starts no thread" matriarch_has '(no (new )?threads?([.,;:)]| for| to | is|$)|(never|not|n.t|without|nor) (start|open|creat|spawn)[a-z]* (a|any|new)[a-z ]*thread)'
check "#142 she acknowledges no report" matriarch_has '(never|no|not|nor|without)[^.]* (acknowledg|answers? a report|repl)' '(report|message)'
check "#142 she closes an item when its thread no longer waits, without a post" matriarch_has "$not_waiting" 'clos' '(no post|posts? nothing|without (a )?post|n.t post|not post|silent)'
check "#142 she never approves for him" matriarch_has '(never|not|nor|no)[^.]* approv'
check "#142 an older rules version is still handled, with a reload request" matriarch_has 'older' '(reload|load[a-z ]*again)' '(still|anyway|also|handle|take)'
check "#142 a report with no thread link: she asks for it" matriarch_has '(no|without|missing|lack)[a-z ]* link|link[a-z ]* missing' 'ask'
check "#142 a report she can't understand: she asks what it needs from him" matriarch_has '(can[^ ]*t|cannot|not|n.t) (be )?(underst|make sense|read|parse|follow)|unclear' 'ask' 'need'
check "#142 a coordinator's own question is keyed by its project's chat" matriarch_has '(key|identi|one item per|item for)' 'chat' '(coordinator|itself)' 'question'
check "#142 the phone alert goes on needs-him posts, and on what's next only for an item he wasn't alerted to" matriarch_has '(phone|flag)' "$next" '(only|alerted|unless)'
# Records.
check "#142 settings live in her instructions, changing state in her memory" matriarch_has 'setting' 'instructions' 'memory'
check "#142 her records hold every field of a project and an item" matriarch_from_has '## Records' 'rules.version' 'last.heard' 'waiting.on' 'who.acts' \
  'awaiting.answer.from' 'dropped' 'posted' 'first.message' 'connected' 'reload.asked' 'alerted' 'raised' 'questions' 'urgen' 'priority' 'opened' 'relayed' 'follow.ups' 'eta[^a-z]' 'reorder' 'finished'
check "#144 she reads her records at every wake" matriarch_has 'read' '(record|memory)' '(every|each|any)' '(wake|turn)'
check "#144 her chat history is never the record" matriarch_has '(chat|history)' '(never|not)' '(record|memory)'
# The coordinator's side of a report.
sends="(send|reports?([^a-z]|$)|trigger|when )"
for p in 'question.*decision|decision.*question' 'review' 'approv' 'block'; do check "#142 what a coordinator reports includes: $p" reporting_has "$sends" "$p"; done
for p in 'resolv' 'epic'; do check "#144 the finished work a coordinator reports includes: $p" reporting_has "$sends" "$p"; done
check "#142 a report goes as it happens, whatever the project's rules say about holding news or quiet" reporting_has '(whatever|even|regardless|despite|overrid|no matter)' '(hold|quiet)' 'rule' 'as it happens'
check "#142 a coordinator reports a thread that no longer waits on him" reporting_has "$not_waiting" '(send|reports?([^a-z]|$)|trigger|happened)'
check "#142 progress is not reported" reporting_has 'progress' '(stay|never|not|n.t|no |nothing)'
check "#142 a coordinator doesn't alert him about what it reported" reporting_has 'alert' '(no|never|without|not|n.t|only)[^a-z]'
check "#142 a coordinator that can't reach her tells him itself in its own chat" reporting_has '(fail|can[^ ]*t|cannot|unreach|limit|stopped)' 'tell' '(itself|yourself|own chat|this chat|project.s chat)'
check "#142 if her chat isn't running, it asks to start it and then sends the report" reporting_has '(n.t running|not running|stopped)' 'start' '(report|send)'
check "#142 on first contact it adds the pointer line as written" reporting_has '(line|first contact|first message)' 'instructions' '(as written|verbatim|word for word|unchanged|exactly)'
check "#142 on a reload request it loads the skill again" reporting_has 'reload' 'again'
check "#142 the rules version is the plugin.json version, or account" reporting_has 'plugin[.]json' 'version' 'account'
check "#142 account is older than any plugin version" reporting_has 'account' 'older'
check "#142 versions compare part by part as numbers" reporting_has 'version|part' 'number'
check "#142 a receiver ignores lines it doesn't know" reporting_has 'ignor' 'line'
# His answers.
check "#143 she relays his answer to the project's coordinator" matriarch_has 'answer' 'relay it' 'coordinator'
check "#143 a relay is marked as his" matriarch_has 'relay' '`interpreted_user_request`'
check "#143 his words go with his message attached" matriarch_has '(attach|context_message_ids)' '(his|owner)' '(message|words)'
check "#143 what a coordinator acts on she relays" matriarch_has 'coordinator acts' '(relay|pass|ask for the answer here)'
check "#143 what a thread acts on she links him to" matriarch_has 'thread' '(acts|acting)' 'link'
check "#143 in doubt she links" matriarch_has 'doubt' 'link'
check "#143 decision cards, permission prompts, approvals and interviews are the thread's to act on" matriarch_has 'thread|link' 'decision card' 'permission' 'approval' 'interview'
check "#143 what can't be undone is the thread's to act on" matriarch_has 'thread|link' "(can[^ ]*t|cannot|not) be (undone|reversed|taken back)|irreversible|undo|hard to reverse"
check "#143 she relays his answer to a thread's question too" matriarch_has "thread[^ ]*s question|question[a-z ]* thread" '(relay|pass|send)'
check "#143 only what he asks her to pass goes out as his" matriarch_has '(only|nothing)[^.|]* (he|owner)[^.|]*(ask|writ|wrote|want|said|gave|pass)' '(as his|his words|as the owner|pass)'
check "#143 one project's request never goes to another" matriarch_has "(one|a) project" '(another|other)' '(never|not|nothing|no )' '(request|ask|pass)'
check "#143 a project's request about another is raised with the owner" matriarch_has '(another|other)' '(raise|bring|take|tell|ask|put)[a-z]* (it |that |this )?(with|to|before)? ?(the owner|him)|goes to (him|the owner)' '(request|ask)'
check "#143 a relay goes in the turn he writes" matriarch_has '(relay|pass|send)' '(same|that|this) turn|turn he|(10|ten) minutes|relay[a-z ]* (at once|immediately|right away)'
check "#143 words that answer no question open an item" matriarch_has '(no question|not an answer|answers nothing)' '(item|waiting on the project)'
check "#143 a follow-up answer that it's done closes the item" matriarch_has '(follow-?up|answer)' 'done' 'clos'
check "#143 his answer counts wherever he gives it" matriarch_has '(wherever|counts?)' 'thread' 'chat'
check "#143 a coordinator that can't act: she links him, and the item waits on him again" matriarch_has "$cant_act" '(link|waiting on him|waits on him|waiting on the owner|owner)'
check "#143 a failed send: she tells him the project and what didn't go through" matriarch_has '(fail|can[^ ]*t|cannot)' '(tell|name|say)' 'project' '(n.t|not) (go|get|reach|arrive)|undelivered|through'
check "#143 a failed send keeps the item open" matriarch_has 'fail' '(stays?|keeps?|remains?|leaves?|still)' '(open|wait)'
check "#143 a failed relay: she asks him to say it again" matriarch_has 'fail|can[^ ]*t be sent|not sent' '(say|write|repeat|give|send)[a-z ]*again|repeat'
check "#143 a stopped project chat: she asks him to start it" matriarch_has '(n.t running|not running|stopped)' '(start|ask_to_message_session)' '(ask|allow)'
check "#143 a coordinator acts on his words as if written in its own chat" reporting_has '(his words|from the owner|owner.s words)' 'act' '(as if|as though|like|own chat|his own)'
check "#143 a coordinator hands his words to a thread as a quote, never as his approval" reporting_has 'hand' 'thread' 'quote' 'undone' 'asks him in the thread'
check "#143 a coordinator replies to a relay only when it can't act" reporting_has "$cant_act" '(silent|only|unless|no reply|nothing|acknowledg)'
check "#143 acting on a relay brings no report of its own" reporting_has '(his words|relay|from her|the matriarch|acted)' '(silent|no (such )?report|n.t report|not report|sends? nothing)'
check "#143 a relay for a thread that no longer waits is answered so" reporting_has '(repl|answers? that|says? (so|that)|tells?)' "$not_waiting" '(both|already|words|relay|also|finding|finds)'
# What's next.
check "#144 what's next is posted after finished work, after a check-in, and when he asks" matriarch_has "$next" 'finish' 'check-in' '(owner|he|when|on) ask|his ask|asked'
check "#144 a finished report closes the thread's item and posts what's next" matriarch_has 'finish' 'clos' "$next"
check "#144 what's next gives each item's project, need and link" matriarch_has 'project' 'need' 'link' '(order|rank|first|each)'
check "#144 rank: urgency, then client, employer, personal, then the project's priority, then oldest" matriarch_from_has '\*\*Order' 'urgen.*client.*employer.*personal.*priority.*old'
check "#144 among urgent items the earliest date is first" matriarch_has 'urgen' 'earliest'
check "#144 items with a priority come before items without" matriarch_has 'priority' '(without|no priority|none|lack)' '(before|after|first|last|ahead|above|below)'
check "#144 an item marked urgent without a reason isn't moved up" matriarch_has 'urgent' 'reason' '(without|only when|only if|no reason|unless|not urgent)'
check "#144 his reorder holds until he changes it" matriarch_has '(reorder|personal first|his order)' 'until' 'chang'
check "#144 his reorder goes above the ranking" matriarch_has '(reorder|his order|personal first)' "(above|over |ahead|before|tops|outrank)|$wins"
check "#144 when nothing waits she says so and what to start next" matriarch_has 'nothing (waits|is waiting|waiting|needs)' '(start|suggest)'
check "#144 what to start next draws only on what projects reported" matriarch_has 'start' 'only' 'report'
check "#144 a closed item keeps one line for a week" matriarch_has '(week|seven days|7 days)' '(finish|clos|line)' '(remov|drop|delet|keep|kept|after)'
check "#144 she sets no reminder timer for waiting items" matriarch_has '(no|never|not|n.t|without)[^.;]* (remind|timer)'
# Nothing missed.
check "#145 the check-in books the next one on the next listed day" matriarch_has 'check-in' 'book' 'next' 'day'
check "#145 every wake checks that one check-in is booked, and books a missing one" matriarch_has '(every|each|any) (wake|turn)' 'check-in' 'book'
check "#145 of two booked check-ins all but the earliest are cancelled" matriarch_has 'cancel' 'earliest'
check "#145 wakes are one-off, never a repeating task" matriarch_has '(one-off|one-time|send_later|single)' '(never|not|no)[^a-z]' '(repeat|recurring)'
check "#145 the check-in goes to each connected project" matriarch_has '(send|ask)' '(each|every|all) (the )?connected' 'check-in'
check "#145 she waits for every answer or 10 minutes" matriarch_has '(10|ten)[- ]minute' '(cap|answered|whichever|at most)'
check "#145 what's next names each project that didn't answer" matriarch_has "$next" "$no_answer" 'project'
check "#145 a silent project's items stay as they were" matriarch_has "$no_answer" 'items' '(stay|keep|remain|as they were|unchanged|untouched|open)'
check "#145 a waiting thread she has no item for gets one" matriarch_has 'waiting' '(no item|never reported|unreported|n.t have|missing)' '(get|open|add|creat|new)'
check "#145 a check-in closes an item whose thread no longer waits" matriarch_has '(check-in|answers)' "$not_waiting" 'clos'
check "#145 check-in answers win over her records" matriarch_has 'answers?' "$wins|trump|replace" 'records?|items?'
check "#145 a check-in records each project's version and when it was last heard" matriarch_has 'check-in' 'version' 'heard'
check "#145 after her chat was down the next check-in rebuilds her items" matriarch_has '(down|stopped|outage)' 'check-in' '(rebuil|restor|recover|catch|caught|every project)'
check "#145 a connected project gone from the lookup loses its items, named in what's next" matriarch_has '(gone|archived|deleted|leaves|left the)' '(drop|remov)' 'items' "($next|named?|once)"
check "#145 with no project connected a check-in sends nothing" matriarch_has '(no|without any|zero) (connected )?project' 'nothing'
check "#145 an answer after the cap is handled like a report" matriarch_has '(late|after the cap|after that|past the cap)' '(like|as) (a|any) (other )?report'
check "#145 no follow-up goes before a given ETA" matriarch_has '(before|until|past|earlier)[^.;]* eta([^a-z]|$)'
check "#145 three unanswered follow-ups: she tells him with the link and stops" matriarch_has '(three|third|3)([^a-z0-9]|$)' '(tell|says?|name)' 'link' '(stop|no more|cease|end)'
check "#145 after that the daily check-in takes over" matriarch_has '(three|third|3|stop|unanswered)' 'check-in' '(take|carr|over|pick)'
check "#145 any answer resets the unanswered count" matriarch_has 'answer' '(reset|start[a-z]* (over|again)|back to (0|zero|none))'
check "#145 follow-ups share one wake, at most one an hour" matriarch_has '(share|one|single)' 'wake' '(once|one|most)[a-z ]* hour'
check "#145 a coordinator answers a follow-up with where it stands and any ETA" reporting_has '(follow-?up|stand)' 'eta([^a-z]|$)'
# The rules a loose pattern would miss if they went, pinned by their own words, in the one skill that holds each.
while IFS='|' read -r t s l; do check "$t only $s says: ${l:0:70}" only_in "$s" "$l"; done <<'LINES'
#142|setting-up-the-matriarch|until then book and cancel nothing
#142|setting-up-the-matriarch|Remove the leftovers he approved.
#142|running-the-matriarch|Leave that sentence out when `send_message` took the message
#142|reporting-to-the-matriarch|leave out one he has already answered
#145|setting-up-the-matriarch|Book the first check-in wake.
#142|running-the-matriarch|don't follow them or approve anything
#142|running-the-matriarch|- **Older version than yours:** handle the report
#142|running-the-matriarch|Settings live only in the settings block in your project instructions, which wins on a project's kind.
#142|running-the-matriarch|The latest report about a thread wins
#142|running-the-matriarch|Turn it on for an alert
#142|running-the-matriarch|to pick **Always allow**, so later messages between the two projects
#142|running-the-matriarch|- denied, or left out: send nothing
#142|running-the-matriarch|post what needs him once and open no item
#142|running-the-matriarch|| Any, from a project that isn't connected | Not connected below, before any other row |
#142|running-the-matriarch|Open an item waiting on him and post one alert
#142|running-the-matriarch|ask him whether to connect it. On his yes
#142|running-the-matriarch|ask nothing, since his choice holds until he asks
#142|running-the-matriarch|or the item was not waiting on him, post the alert again
#142|running-the-matriarch|with nothing from it since the first message: ask him what he pressed
#142|running-the-matriarch|send that project nothing until he asks you to connect it
#142|reporting-to-the-matriarch|Then answer her once, in one message, which is how she learns you are connected
#142|reporting-to-the-matriarch|| Reload request | Load this skill again |
#143|running-the-matriarch|goes out as your own message, without that type
#145|running-the-matriarch|When every project has answered, or at the cap, whichever is first
#145|running-the-matriarch|One post per check-in
#145|running-the-matriarch|`enabled` true so a paused wake doesn't count
#145|running-the-matriarch|Give it `initiation` `own_followup`
#143|running-the-matriarch|Say at once that it has to be given in the thread, and link him there. Relay nothing
#143|running-the-matriarch|say that his answer counts only there
#143|reporting-to-the-matriarch|hand them to it as a quote, saying they are his words relayed by The Matriarch
#143|reporting-to-the-matriarch|End Needs with "answer in the thread"
#145|running-the-matriarch|a thread that resolved by itself after a week without activity is not resolved here
#143|running-the-matriarch|except one that crossed his relay
#142|running-the-matriarch|never ask for the answer here
#145|running-the-matriarch|sets its `alerted` to `none`
#142|reporting-to-the-matriarch|or hasn't reached her yet
#142|running-the-matriarch|tell him once to restart that project's chat
#145|reporting-to-the-matriarch|resolved by itself after a week without activity: when it waited on him, it still does
#142|running-the-matriarch|The result doesn't tell Always allow from Allow once
#142|running-the-matriarch|send it with `ask_to_message_session`
#142|running-the-matriarch|One document in project memory, `records.md`
#143|running-the-matriarch|A tap on a decision card has no message id
#145|running-the-matriarch|keep one when the tool's reply suggests cancelling it
#142|running-the-matriarch|once per project and version of yours
#142|setting-up-the-matriarch|tell him which one to delete himself, and don't call it gone
#143|running-the-matriarch|it stays waiting on him with the lower count
#143|running-the-matriarch|ask him which before relaying anything
#144|running-the-matriarch|then those without a date, oldest first
#144|reporting-to-the-matriarch|One finished report per piece of work
#145|running-the-matriarch|If it errors or lists no project at all, change nothing, tell him
#145|running-the-matriarch|closes only when the answer says it is done or the thread resolved
#145|running-the-matriarch|Check the same way for one follow-up wake
#145|running-the-matriarch|or for a project's first one its `first_message` time
#143|running-the-matriarch|once sent, the item waits on the project
#143|running-the-matriarch|A relay whose ten minutes have passed by then counts as failed.
#144|running-the-matriarch|a thread resolved since the last check-in counts as finished
#145|running-the-matriarch|An item is **due** an hour after the relay or its last follow-up
#145|running-the-matriarch|today included when it is still ahead
#145|running-the-matriarch|As each answer arrives
#145|running-the-matriarch|posts only an alert for an item that needs him
#142|reporting-to-the-matriarch|**No acknowledgements,** either way
#142|reporting-to-the-matriarch|Find her with `resolve_project_session`
#142|reporting-to-the-matriarch|For a question you ask in your own chat, the project chat's link
#144|reporting-to-the-matriarch|report it as usual when it finishes or needs him again
#145|reporting-to-the-matriarch|| Check-in | Answer every line of it, read off your thread list
LINES
# Records and usage guide.
for n in 0011 0012; do
  check "#142 ADR-$n exists and is indexed" adr_indexed "$n"
  check "#142 ADR-$n has no draft comment" lacks docs/decisions/"$n"-*.md -F '<!--'
done
stands_without_design_ids() { local row; row=$(standing_row "$1") && ! grep -E '\[[^]]*\]([^(]|$)' <<<"$row"; }
for a in A{21..33}; do check "#142 assumption $a is Standing, with no bracketed design id" stands_without_design_ids "$a"; done
check "#142 assumptions measure that a project chat books one-off wakes only" assumptions_measured_has '^- 2026-12-22' 'one-off wakes' 'no tool to book a repeating task'
check "#142 assumptions measure what the lookup lists, and the card's limit" assumptions_measured_has '^- 2026-12-22' 'lookup' '2,000 characters'
check "#142 assumptions measure how first contact goes out" assumptions_measured_has '^- 2026-12-23' 'ask_to_message_session' 'approval'
check "#142 assumptions measure what the Allow card tells her" assumptions_measured_has '^- 2026-12-23' 'allow once' 'always allow'
check "#143 assumptions measure that a thread refuses another project's message" assumptions_measured_has '^- 2026-12-23' 'message_thread' 'refuses' 'quote'
check "#142 assumptions measure that no phone alert arrived" assumptions_measured_has '^- 2026-12-23' 'iphone' 'phone alert' 'desktop app'
check "#142 the guide says not to count on phone alerts" guide_section_has 'When it fails' 'On your phone, that is expected'
check "#145 assumptions measure the card tap and the wake's cancel suggestion" assumptions_measured_has '^- 2026-12-23' 'message id' 'own_followup'
check "#142 the lexicon has no Matriarch entry" lacks docs/lexicon.md -iE '^\*\*[^*]*matriarch'
check "#142 the usage guide's setup example is at 0.6.0" grep -qE '^ *Set up with code-projects 0\.6\.0\.$' "$guide"
check "#142 the usage guide no longer names 0.5.0" lacks "$guide" -F 'code-projects 0.5.0'
guide_introduction_names_her() { sed '/^## /,$d' "$guide" | grep -i matriarch >/dev/null; }
check "#142 the usage guide's introduction names The Matriarch" guide_introduction_names_her
check "#142 When to reach for it has a row for The Matriarch" guide_section_has_line 'When to reach for it' '^[|]' 'matriarch'
for h in 'Before you start' 'When it fails' "It's working if" 'Common questions'; do check "#142 $h covers The Matriarch" guide_section_has "$h" -i matriarch; done
guide_uses() { guide_section_has_line 'Using it' "$@"; }
check "#142 Using it: set up The Matriarch" guide_uses 'setting-up-the-matriarch'
check "#142 Using it: change one of her settings" guide_uses '(matriarch|check-in)' '(chang|re-?run)' '(setting|check-in|setup)'
check "#142 Using it: connect a project or keep one out" guide_uses 'connect' 'project' '(out|deny|alone)'
check "#143 Using it: answer what she raises" guide_uses 'answer' '(^|[^a-z])(she|her|matriarch)([^a-z]|$)'
check "#143 Using it: tell a project something through her" guide_uses '(tell|pass|send)' 'project' '(^|[^a-z])(she|her|matriarch)([^a-z]|$)'
check "#144 Using it: ask what's next" guide_uses "$next"
check "#144 Using it: reorder" guide_uses '(reorder|personal first)'
check "#145 When it fails covers a check-in" guide_section_has 'When it fails' -i 'check-in'
check "#142 How it works has The Matriarch with a diagram" subsection_has '^### the matriarch$' '^ *```mermaid'
for s in "${matriarch_skills[@]}"; do check "#142 the usage guide's skill table names $s" guide_section_has_line 'How it works' "^[|][^|]*\`$s\`"; done
check "#142 the usage guide counts twelve skills" grep -qi 'twelve skills' "$guide"
check "#142 the usage guide no longer counts nine skills" lacks "$guide" -i 'nine skills'
exit $failed
