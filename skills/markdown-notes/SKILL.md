---
name: markdown-notes
description: Captures reusable Lunar payments knowledge as Markdown in the Payments Knowledge Wiki. Use when a conversation clarifies a payment domain, service boundary, flow, investigation, or resolved incident, or when asked to maintain wiki notes.
---

# Markdown notes

During substantive conversations, save verified findings or corrections at useful checkpoints without waiting to be asked. Focus on reusable payments knowledge, not transcripts or one-off details. If there is nothing worth adding, leave the wiki unchanged. Respect requests not to save and keep the primary task first.

## Write to the Payments Knowledge Wiki only

1. Use `PAYMENTS_KNOWLEDGE_WIKI` if set. Otherwise use the current checkout if it is the Payments Knowledge Wiki, or look in `$HOME/lunar/payments-knowledge-wiki`. Confirm that it contains `knowledge/index.md`.
2. Read `skills/payments-knowledge/SKILL.md` from that checkout and follow its Recall, Learn, and Incident workflows as applicable. Search before writing, update the closest page, cite evidence, and verify the links and required checks.
3. Write only to the wiki's `knowledge/` tree. For new notes, keep the frontmatter title and start the body with prose or a useful section heading, not a repeat of the title. Report the paths changed.

If the wiki is unavailable or unwritable, say so and suggest the update without saving it anywhere else. Do not write to a separate local notes folder or a service repository.
