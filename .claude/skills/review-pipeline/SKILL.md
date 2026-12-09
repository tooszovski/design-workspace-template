---
name: review-pipeline
description: "Review a design before handoff: run /design.audit, start the design reviewers by mode, collect the four control questions, merge the findings. Use when the design is complete and the audit is clean (ревью, проверь макет)."
---

# review-pipeline

1. Read `specs/workflows/review-pipeline.spec.md`.
2. Make sure that `/design.audit` has no CRITICAL finding. If it has one, stop and fix it first.
3. Select the reviewers from the mode table of the spec: `reviewer-designsystem`, `reviewer-a11y`, `reviewer-ux-copy`.
4. For each selected reviewer, write a brief with the skill `brief`. Put the matched `specs/domain/*.spec.md` files in the input files.
5. Start the selected reviewers in one message. Do not start more than 3.
6. Make sure that each checkpoint has the `Questions:` block. If a block is missing, send the work back.
7. In Full, add the critique of `specs/workflows/critique.spec.md`.
8. Merge the findings by the pass criterion of the spec.
9. A CRITICAL finding is a Tier 2 stop. A new CRITICAL finding is a failed attempt of the author model (`specs/workflows/reroute-limits.spec.md`).
