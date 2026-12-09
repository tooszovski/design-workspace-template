---
name: anti-slop
description: "Check design docs, the handoff and UI copy against the text signs S-17..S-20. Use before a commit, before a handoff and when the user asks for a slop check (слоп, вычисти, самопроверка текста)."
---

# anti-slop

1. Read `specs/workflows/critique.spec.md`, section 6.
2. Check the text against each sign S-17..S-20 of that section.
3. For UI copy in Standard or Full, the agent `reviewer-ux-copy` does this check (skill `review-pipeline`).
4. Correct each finding, or record why it stays.
5. Result: the list of findings with file and line, or "no findings".
