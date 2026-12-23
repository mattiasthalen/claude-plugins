# ADR-0011 — Projects tell The Matriarch as it happens; one daily check-in catches the rest

**Status:** Accepted (2026-12-22)

## Context

The owner works across several Claude Code projects, and their threads' needs interleave: an urgent client thread can wait while he works on something else in another project. The Matriarch is one of his projects whose coordinator is his single contact point across the others. Its first setup ran rounds: at set times it asked each project what was going on. The owner rejected it because she must be on call the moment a project has something for him.

Two platform facts constrain the choice. A message from another project gives the receiving coordinator a turn within moments (seen, not documented). A project chat can book one-off wakes to the minute and list and cancel its own, but has no tool to book a repeating task (the coordinator's own tool check, 2026-12-22).

## Decision

Each connected project's coordinator sends The Matriarch a report the moment a thread needs the owner, finishes, or stops waiting on him; she never polls for news. Once a day, at the owner's set time, days, and time zone, she asks every connected project for its state read off its thread list, which catches what was never reported and projects gone quiet. Each check-in books the next as a one-off wake, and every wake she takes checks that the next one is booked and books it if missing. Between check-ins she follows up only on items waiting on a project, an hour apart and never before an ETA the project gave, and stops after three unanswered.

Rejected:

- **Scheduled rounds as the main channel:** news waits for the next round, so she is never on call.
- **Hourly check-ins:** each one costs a turn in her and in every project, and the reports already carry the news.
- **A round only on quiet mornings, or extra check-ins for priority projects:** the follow-ups and one daily check-in cover what those would catch.
- **Asking every project while anything is open:** only the project that owes an outcome knows it.
- **A repeating scheduled task for the check-in:** a project chat cannot book one.

## Consequences

- She is only as current as the coordinators' reports; a report never sent surfaces at the next check-in, up to a day late.
- Her turns grow with events, not with time.
- If her chat stops and the next check-in wake does not start it, check-ins stop silently until the owner writes to her or a project reports, and the next wake rebooks the chain.
