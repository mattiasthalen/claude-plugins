---
name: "writing-usage-guides"
description: "Usage guide for what a project ships: its shape, conventions and done-when list. Load when outlining, writing or checking a usage guide."
---

A usage guide is for the teammates who use and maintain a feature, mainly humans. It relieves their load: what the feature does, when to reach for it, where it sits. Its path and title come from the project's usage-guide setting; when the guide exists, add to it.

## Stages

- **Design** outlines it: the reader and what they already know, the tasks they do, the rules they must keep, the failures they meet, the leading word, and the path and title from the usage-guide setting.
- **Build** writes the sections from the built code.
- **Build's review** checks them: a fresh-context reader follows the guide as written, and every item under Done when passes.

## Shape

In this order. Drop a heading with nothing under it, except Common questions.

1. **Introduction**, no heading: who it is for; the job in one sentence; the defining constraint, the one fact that makes the feature behave differently from the obvious default; where a newcomer starts, naming the first how-to.
2. **When to reach for it**: the trigger boundary, and the neighbour that fits better outside it. Choices go in a table: condition left, what to reach for right.
3. **Before you start**: install, setup, settings.
4. **Using it**: how-tos titled by task ("Merge a stack", not "Merging"), one goal each, at most about ten steps. Real commands, file names and messages from the built code.
5. **How it works**: the leading word, the parts, where each rule lives. A Mermaid diagram when the feature has a flow (stages, hand-offs, states). Link the ADRs, lexicon and assumptions rather than repeating them.
6. **When it fails**: each entry keyed by the symptom the reader sees (the real message, the behaviour), then its cause and fix.
7. **It's working if**: signs the reader can check in their own work, without reading the code.
8. **Common questions**: bold question, answer beneath, sharpest first. Only questions with evidence: a design interview, a PR review comment, the scope's why, real use. With none yet, say how to ask one: file a ticket in the project's tracker, named from the tracker setting.

A change adds under the existing headings: the guide is organized by topic, and each change lands in the topics it touches.

## Conventions

- The builder is the expert; write for the newcomer, and explain more than feels needed.
- Ground every term before it is used. Each fact has one home; every other place links to it.
- Steps: goal before action, one action per step, the result right after it.
- Branches go in tables or lists.
- Say the unflattering thing where it is true, such as a known gap.
- A change to behaviour the guide describes updates that text in the same change.

## Done when

- The introduction states the defining constraint and names where a newcomer starts.
- Every how-to runs as written from a fresh context, with real commands, file names and messages.
- Every rule the guide states matches the code.
- Every how-to is titled by task; the guide holds no tutorial.
- Every heading present has content, except Common questions, which is always present.
- Every It's working if sign is checkable without reading the code.
- Every common question traces to evidence, or the section says how to ask one.
- Every link resolves.
