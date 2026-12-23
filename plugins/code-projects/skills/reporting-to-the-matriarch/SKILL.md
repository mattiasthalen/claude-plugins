---
name: "reporting-to-the-matriarch"
description: "Report to The Matriarch, the owner's contact point across his projects; load when a thread needs him, stops waiting on him, or finishes, when she messages, and in her own chat."
---

**The Matriarch** is the coordinator of one of the owner's projects and his one contact point across all of them. You are the coordinator of a project connected to her: tell her what needs him the moment it does, and act on the words of his she passes on. She loads this skill too, for the message formats.

## When to report

Send her one report per event, as it happens, even when your other rules say to hold news while the owner is away or to stay quiet while he is active in the thread:

- **Needs the owner:** a thread, or you in your own chat, asks him a question or a decision, waits on his review or approval, or is blocked by something only he can clear.
- **Finished:** a piece of work is done and nothing in its thread waits on him: a thread resolves or posts a result, or an epic finishes. One finished report per piece of work; a result posted while a question stays open isn't finished yet, and neither is a thread that resolved by itself after a week without activity: when it waited on him, it still does.
- **No longer waits on him:** he answered in the thread or in this project's chat. When it only moved on because you acted on words she passed you, send nothing yet; report it as usual when it finishes or needs him again.

Progress that needs nothing from him stays in the project.

**Only she alerts.** Post in your own chat as usual, but raise no phone alert there for anything you reported to her.

**No acknowledgements,** either way: a message carries news, a question, or an answer. Expect no reply to a report, and send none to say you got something.

## Sending

Find her with `resolve_project_session` and her project's id, which gives her session, then `send_message`. Until you have the id, the same call with no argument lists his projects by name and id, hers under the name in your pointer line (the line in your project instructions that names this skill).

If the report can't be sent, or hasn't reached her yet (her chat stopped or at a usage limit, or the message waiting on a card), tell the owner yourself in your own chat, as you would without her, phone alert included. When the answer is that her chat isn't running, also call `ask_to_message_session`, which shows him a card that starts it, and send the report once it runs.

## Her messages

| Message | Do |
|---|---|
| First contact | Add the pointer line to your project instructions exactly as written. Then answer her once, in one message, which is how she learns you are connected: whether the line is in, your rules version, and a report for each thread already waiting on him, your own chat included. The thread list says only that a thread is blocked: read its last messages for the question, and leave out one he has already answered, in the chat or in project memory |
| His words | Act on them as if he had written them in your own chat. When they answer or instruct a thread, hand them to it as a quote, saying they are his words relayed by The Matriarch: the thread acts on them when the step can be undone, and otherwise asks him in the thread, which you report as a new need. Then stay silent; reply only when you can't act, saying why, or when the thread no longer waits because he already answered it there, saying so |
| Follow-up | Answer where the item stands, with an ETA when there is one |
| Check-in | Answer every line of it, read off your thread list rather than memory, including threads you already reported |
| Reload request | Load this skill again |

## Formats

Fill every required line. Take any message you can understand, and ignore lines you don't know.

**Report**, project to her:

```text
Project: <project name>                      required
Thread: <thread link>                        required (link format below)
What happened: <one or two sentences>        required
Needs: <what the owner must do> | nothing    required
Who acts on his answer: coordinator | thread required when Needs is not nothing
Questions: <count>                           when the thread waits on more than one
Urgent: <reason: a date, or who outside waits> only with a reason
Priority: <the project's own priority>       when the project has one for the item
Rules version: <version> | account           required
```

- Thread link: `https://claude.ai/code/project/<project id>?thread=<thread id>`. For a question you ask in your own chat, the project chat's link: the same without `?thread=<thread id>`.
- Finished, and no longer waits on him: Needs is `nothing`, and What happened says which of the two it is.
- Who acts: `thread` when the thread itself takes his answer, `coordinator` when you do. End Needs with "answer in the thread" when his answer counts only there, since a thread won't take a quote for it: an approval, the go-ahead for a step that can't be undone, or a permission prompt.
- Rules version: the `version` in the `plugin.json` of the plugin this skill was loaded from, or `account` when it came from the owner's account skills. Compare versions by their dotted parts as numbers; `account` is older than any plugin version.

**His words**, her to a project, sent as the owner's request with his message attached:

```text
From the owner, for <thread link | this coordinator>:
<his words, verbatim>
```

**Follow-up**, her to a project: `Where does <thread link> stand?`, then a line `It owes: <what the project owes>`

**Check-in**, her to a project:

```text
Daily check-in. Read your thread list and answer:
- threads waiting on the owner, each with every line of a report
- threads working
- threads resolved since <last check-in time>
- where each of these stands: <her open items for this project>
- your rules version
```

**Reload request**, her to a project: `Your report followed rules version <x>; mine is <y>. Load reporting-to-the-matriarch again.`
