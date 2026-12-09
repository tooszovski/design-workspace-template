---
name: worklog
description: "Write the worklog, a phase checkpoint, the session handover and the final agent-log of a task. Use in Full mode, for a task longer than 2 hours, at a session boundary and after the merge (worklog, чекпойнт, хэндовер, agent-log)."
---

# worklog

1. Read `specs/workflows/checkpoint.spec.md`.
2. Write the phase checkpoint or the session handover by that spec.
3. For the final log after the merge, read `specs/workflows/agent-log.spec.md`.
4. Write `agent-log.md` by that spec.
5. Write the final worklog line with the marker `— DONE:` (`specs/core/vault-contract.spec.md`, section "The worklog as a completion signal").
6. Output: the checkpoint file, `agent-log.md` and the worklog line.
