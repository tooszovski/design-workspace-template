---
name: task-metrics
layer: workflow
purpose: Task quality, telemetry provenance, assessment coverage and metric definitions inside existing task logs
applies_to:
  loaded_for_modes: ["quick", "standard", "full"]
owner: design-lead
---

# Task Metrics

## Record and ownership

Метрики дополняют существующий lifecycle задачи. Нового task tracker нет. Design Lead (в Quick — исполнитель) добавляет блок по `per-task/TASK-METRICS-TEMPLATE.md` в `worklog.md` при старте. На границе сессии, review и handoff он дописывает snapshot с новым `recorded_at`; старые записи не меняет. В `agent-log.md` раздел `Task metrics` содержит итоговый snapshot и ссылки на worklog и review checkpoints. В Quick без agent-log итог остаётся в worklog. Неизвестные данные не блокируют handoff, но причина пропуска обязательна.

`schema_version: 1` описывает формат записи, а не статус задачи. `workspace_id` + `task_id` — ключ задачи; `session_id` — ключ сессии клиента, `parent_session_id` связывает subagent с родителем. У каждой сессии собственные `client`, `client_profile`, `model`; смена модели — новая attribution-запись с отдельным `attribution_id` и окном. Имена профилей — безопасные локальные labels, без account IDs и credentials. Нет достоверного ID — `null` и причина, не выдуманный UUID.

Все времена — ISO 8601 с timezone. `started_at` — первое фактическое действие по задаче, не время создания тикета. `resolved_at` — момент явного подтверждённого acceptance pass; пока acceptance unknown/partial/fail — `null`. Старые задачи без доказуемых дат не восстанавливать по mtime. Merge и DONE не заполняют resolved_at автоматически.

## Review, acceptance and integration

Reviewer пишет verdict (`pass|fail|unknown`), actor, assessed_at, method, evidence и `reviewed_commit_sha` в checkpoint. Он отдельно сверяет AC и использованные источники. Design Lead переносит эти данные в snapshot без усиления вывода. Один reviewer может выполнить обе проверки; полномочия на продуктовую/device acceptance определяют правила проекта.

Acceptance хранит каждый AC со статусом `pass|fail|partial|unknown|not_applicable` и evidence. `not_applicable` требует явного обоснования и согласованного scope. Общий acceptance `pass` разрешён только когда все применимые AC прошли, нет partial/unknown и есть actor, method, evidence, assessed_at. Технический успех команды, зелёный build, review pass, открытый PR и merge сами по себе не доказывают успех задачи.

`task_success` = `success` только при подтверждённом acceptance pass; `failure` — при явном итоговом отрицательном assessment; иначе `unknown`. Не считать незавершённую проверку failure. `reviewed_commit_sha`, `acceptance.commit_sha` и `merged_commit_sha` независимы. Rebase/новый commit после review требует проверки применимости verdict; старый verdict не переносить на новую голову автоматически. URL MR/PR, SHA и merged_at заполнять из Git/provider evidence; отсутствие доступа означает `null`.

После merge записывать defect и revert как отдельные события: event_id, related_task_id, kind (`defect|revert`), detected_at, evidence, severity, follow_up_task_id, commit_sha. Пустой список не означает отсутствие дефектов: нужен `observed_until` и метод наблюдения. Не переписывать архив задачи: событие живёт в worklog новой связанной задачи, содержит исходный task_id и ссылку на исходный agent-log. Отчёт объединяет эти события по ключу задачи. Исходный acceptance verdict сохраняется; новый assessment имеет собственную дату и evidence. Отчёт всегда указывает as_of и окно наблюдения.

## Resource telemetry

Каждое измерение содержит measurement_id, attribution_id, session_id, окно [window_start, window_end), source, method, coverage (`complete|partial|unknown`), scope (`task|session`), basis (`delta|cumulative`), series_id и baseline. Source — путь/record ID в экспорте клиента или счётчика provider. Недоступно — значения `null`, coverage unknown и missing_reason. Ноль допустим только как измеренный ноль. Оценку по длине текста не выдавать за telemetry.

Для cumulative записать начальное и конечное значения одной серии; учитывать только разность. Нет baseline — task total неизвестен. Не складывать последовательные cumulative snapshots. Повторный measurement_id дедуплицировать. Не суммировать overlapping windows одной серии. Родительскую aggregate-серию и дочерние сессии одновременно не учитывать; выбрать один уровень и записать excluded_measurement_ids с причиной. Счётчик session scope, который включает другие задачи, не приписывать целиком текущей задаче без task-scoped deltas.

Tokens: input, output, cache_read, cache_write, total_tokens и total_definition. Значение total_tokens брать из source или считать только по документированной семантике provider. Cache может входить в input: не добавлять его повторно. Не смешивать billed tokens с processed tokens. Разные client/provider определения агрегировать раздельно. Tool calls — число попыток вызова, включая retries; отдельно successful_calls и failed_calls. Unknown outcome не приравнивать к success. Команды внутри одного вызова инструмента не считать дополнительными tool calls.

## Sources: support and freshness

Каждое существенное проверяемое утверждение имеет claim_id, source_id/locator, version или published_at (если доступны), checked_at и две независимые оценки:

- Support: `supported|contradicted|partial|unknown`, method, evidence (точный раздел, цитата в допустимых пределах или проверка).
- Freshness: `current|stale|unknown|not_applicable`, method, evidence и criterion (целевая версия или допустимый возраст по задаче).

Недавно открытая страница может быть устаревшей. Отсутствующая дата не подтверждает current. Источник может быть свежим и противоречить утверждению. Если внешних источников не было, записать scope `not_applicable` с причиной; не подставлять 100%. Reviewer проверяет эти поля отдельно от build и acceptance.

## Aggregate definitions

Отчёт фиксирует cohort (workspace, tasks, period, profile/model filter), as_of, единицу анализа и числители/знаменатели. Задачи между профилями считать один раз; multi-profile задачи показывать отдельной группой, не приписывать весь результат каждому профилю.

| Metric | Definition | Unknown / coverage |
|---|---|---|
| Task Success Rate | success / (success + failure) по последнему явному assessment на as_of | unknown исключить из знаменателя; пустой знаменатель → null |
| Assessment coverage | (success + failure) / все задачи cohort | Рядом показать unknown, partial и незавершённые задачи |
| Time to Resolution | resolved_at − started_at, wall-clock, включая ожидание | Только задачи с обеими подтверждёнными датами; показать n, median, p90 и число unresolved; reopened интервалы отдельно |
| Token totals | Сумма неперекрывающихся task-attributed deltas с совместимой total_definition | При partial показать observed subtotal + coverage; полный total null |
| Tool calls | Сумма попыток в тех же допустимых окнах; success/failure отдельно | Показать известные outcomes и unknown; не выдавать tool success rate за Task Success Rate |
| Source accuracy | supported / (supported + contradicted) по уникальным проверенным claim-source парам | partial/unknown отдельно; coverage = (supported + contradicted) / все применимые пары |
| Source freshness | current / (current + stale) по уникальным source-version парам | unknown/not_applicable отдельно; coverage = (current + stale) / все применимые пары |

Источник без содержательной проверки не получает supported. Для source freshness denominator не включает not_applicable. При нулевом denominator значение null. Если один источник поддерживает разные claims, support оценивается отдельно для каждой пары; freshness дедуплицируется по source-version.

## Runtime recorder

Workspace YAML остаётся canonical evidence record. Runtime ledger зеркалирует оценки для dashboard; он не заменяет worklog, agent-log, acceptance или локальные gates.

1. При старте проверить `command -v ai-metrics` и `ai-metrics start --help`. Если команды нет в PATH, использовать установленный package path из runtime instructions текущей среды. Не переносить абсолютный путь этого Mac в shared contract. Интерфейс ниже требует optional `--session` и `--task-key`; старый recorder без них не обходить выдуманными IDs.
2. Если совместимый recorder доступен, вызвать `ai-metrics start "TITLE" --profile PROFILE --task-key "WORKSPACE/TASK"`. Добавить `--session SESSION` только при известном ID; иначе session остаётся null. Сохранить возвращённый ledger ID строкой `runtime_ledger_id: ID` в существующем worklog. При resume использовать этот ID и тот же task key; не создавать вторую lifecycle-запись.
3. На review вызвать `ai-metrics review ID --verdict approved|rejected|unknown --acceptance passed|failed|unknown`. Здесь `|` обозначает выбор одного значения, не shell pipe. Переносить только оценки с actual evidence: YAML review pass/fail/unknown соответствует approved/rejected/unknown; acceptance pass/fail соответствует passed/failed, partial или unknown соответствует unknown. Сохранить SHA, method и evidence в YAML независимо от возможностей ledger.
4. При явном финальном assessment вызвать `ai-metrics finish ID success` для подтверждённого acceptance pass или `ai-metrics finish ID failure` для явного итогового отрицательного assessment. Не вызывать success по merge, build или review alone. Если финального assessment нет, не придумывать его ради finish.
5. Для оценённых источников вызвать `ai-metrics source ID URL --support VERDICT --freshness VERDICT --claim-id CLAIM_ID`. Передать verdict из YAML: support supported/contradicted/partial/unknown, freshness current/stale/unknown/not_applicable. Добавить `--source-version VERSION` только когда версия известна. Если claim ID или URL отсутствует, сначала сохранить unknown и gap в YAML; не изобретать locator или версию.
6. Если recorder отсутствует, несовместим или завершился с ошибкой, дописать gap в worklog: время, команда без секретов, ошибка и недоставленные поля. Продолжить существующий task workflow. При повторной доставке сверить ledger ID и task key, чтобы не продублировать запись.

Runtime recorder не требует правок immutable archived tasks. Позднее evidence хранится в новой связанной задаче по существующим правилам. Эта интеграция не добавляет gates и не меняет момент закрытия задачи.

## Validation

Перед итоговой записью проверить ключи и даты, attribution каждого измерения, evidence verdict'ов, неперекрывающиеся окна и baseline cumulative. Проверить, что отсутствующие значения не стали нулями или pass. Проверка template выполняется отдельно; `scripts/validate-specs.sh` проверяет доступные local rules; содержательную проверку evidence выполняет reviewer. Реальные task logs не сканируются автоматически.

## Cross-refs

- per-task/TASK-METRICS-TEMPLATE.md — блок для существующих task logs
- workflows/checkpoint.spec.md — append-only worklog и handoff
- workflows/review-pipeline.spec.md — reviewer assessment
- workflows/agent-log.spec.md — итоговая запись
- workflows/artifact-discipline.spec.md — архив иммутабелен
