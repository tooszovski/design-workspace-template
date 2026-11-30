---
kind: template
name: task-metrics-template
schema_version: 1
---

# Task metrics block

Скопировать YAML-блок в `worklog.md` при старте. Дописывать snapshots при handoff/review. Итоговый snapshot поместить в раздел Task metrics `agent-log.md` (Quick без agent-log — в worklog). Это не отдельный lifecycle или новый обязательный файл. Правила и enums: `workflows/task-metrics.spec.md`. Заполнить ID задачи; остальные неизвестные значения оставить null/unknown с missing_reason. Элементы списков ниже — форма записи; удалить неприменимые элементы, явно указать причину пустых списков.

```yaml
schema_version: 1
workspace_id: null
task_id: null
recorded_at: null
started_at: null
resolved_at: null
task_success: unknown
missing_reason: null
sessions:
  - attribution_id: null
    session_id: null
    parent_session_id: null
    client: null
    client_profile: null
    model: null
    window_start: null
    window_end: null
    evidence: null
    missing_reason: null
measurements:
  - measurement_id: null
    attribution_id: null
    session_id: null
    series_id: null
    scope: task
    basis: delta
    window_start: null
    window_end: null
    source: null
    method: null
    coverage: unknown
    baseline: null
    input_tokens: null
    output_tokens: null
    cache_read_tokens: null
    cache_write_tokens: null
    total_tokens: null
    total_definition: null
    tool_calls: null
    successful_calls: null
    failed_calls: null
    missing_reason: null
excluded_measurement_ids: []
exclusion_reason: null
review:
  verdict: unknown
  actor: null
  assessed_at: null
  reviewed_commit_sha: null
  method: null
  evidence: null
acceptance:
  verdict: unknown
  actor: null
  assessed_at: null
  commit_sha: null
  method: null
  evidence: null
  criteria:
    - ac_id: null
      verdict: unknown
      evidence: null
      reason: null
integration:
  mr_pr_url: null
  merged_commit_sha: null
  merged_at: null
  evidence: null
sources:
  scope: unknown
  reason: null
  assessments:
    - claim_id: null
      source_id: null
      locator: null
      version: null
      published_at: null
      checked_at: null
      support:
        verdict: unknown
        method: null
        evidence: null
      freshness:
        verdict: unknown
        criterion: null
        method: null
        evidence: null
post_merge:
  observed_until: null
  method: null
  events: []
  missing_reason: null
```

Для cumulative `baseline` — объект с window_start и начальными значениями тех же счётчиков; значения measurement — конечные. Отсутствующий начальный счётчик остаётся null. Для delta baseline = null. `total_definition` описывает включение cache и единицы (processed/billed). Доступную часть нельзя объявлять полным task total.

Форма post-merge event (в новой связанной задаче, если исходная уже в архиве):

```yaml
event_id: null
related_task_id: null
kind: defect
detected_at: null
severity: null
follow_up_task_id: null
commit_sha: null
evidence: null
```
