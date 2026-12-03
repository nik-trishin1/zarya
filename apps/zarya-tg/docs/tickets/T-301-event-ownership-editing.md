# T-301 — Event ownership and in-app admin editing


## Human summary (review this first)

**Will do:**
- Add ownership/status on events and an in-app edit sheet for allowed users (per ADR-014)
- On cancel, notify registrants and admin

**Will not do:**
- Ship as one giant PR — must be split into child tickets before factory enqueue
- Notion-like CMS editing

**Touched areas:** Event model, Mini App details, bot supplementary flows

**Risk:** High as a single ticket — split required

**Smoke check after merge:** Editor sees pencil; unauthorized user does not; cancel notifies

**Reviewer decision:** `[ ] Approved to implement` — only after child tickets exist

---

| Field | Value |
|-------|-------|
| ID | T-301 |
| Title | Event ownership + in-app edit sheet |
| Status | `todo` |
| Spec / ADR | [ADR-014](../decisions/014-event-ownership-and-inline-editing.md) |
| App | `zarya-tg` |
| Estimate | L — **split before factory enqueue** into model, API, UI, bot parity tickets |

## Goal

Events have ownership/status; admins and initiators can edit in-app per the ADR permission matrix.

## Acceptance Criteria (epic-level — split required)

- [ ] `proposed_by_user_id` and `status` on Event per ADR-014
- [ ] API exposes `can_edit` consistently with permission matrix
- [ ] In-app edit sheet (pencil) when `can_edit: true`
- [ ] Cancellation broadcasts to registrants and DM to admin per ADR
- [ ] Bot FSM remains supplementary, not removed
- [ ] Tests for permissions and cancel side effects
- [ ] Frontend lint + build pass

## Out of Scope

- Full CMS / Notion-like editor
- Participant-visible editor for non-initiators

## Implementation Notes

- DoR for factory: create child tickets (T-301a model/API, T-301b Mini App sheet, T-301c cancel broadcast) each ≤1 PR.
- Do not enqueue this epic as a single Automation job.
- **2026-12-03 (Nikita):** desirable for near-term after UX-event-actions + T-302. Key open questions answered below; **owners vs propose** still deferred until implementation time — do not invent that design now.

## ADR-014 `status` — plain Russian (quote the ADR)

В ADR-014 поле **`status`** — это жизненный цикл события в БД (`VARCHAR(20)`, default `'published'`). Допустимые значения (дословно из ADR):

> Values: `draft` (pending approval), `published`, `cancelled`

По-русски:

- **`draft`** — черновик, ждёт одобрения админа (ещё не опубликовано; в permission matrix: «View draft event»).
- **`published`** — опубликовано (значение по умолчанию; видно в публичном списке).
- **`cancelled`** — отменено (`status → cancelled`; публичный список исключает cancelled; на Home — серый оверлей / бейдж «Отменено»).

Связанные действия из ADR: approve черновика → publish + announcement; cancel → broadcast зарегистрированным.

**2026-12-03:** модель `draft` / `published` / `cancelled` **подтверждена** (ок для v1).

## Decisions (answered 2026-12-03 — Nikita)

### 1. Уведомления при правке

**Решение:** после сохранения правок — **промпт** админу/редактору с опциональной кнопкой «Сообщить участникам об изменениях». Не silent, не обязательный auto-broadcast.

**Что есть в боте сегодня (проверено в коде):**

- **Создание** (`event_create.py` + `create_confirm_keyboard`): опциональный анонс — «🔔 Создать и уведомить …» vs «✅ Создать без уведомления» (`admin:create:confirm:notify` / `admin:create:confirm`).
- **Редактирование** (`event_edit.py` + `confirm_keyboard("edit")`): **нет** предложения уведомить участников. После `admin:edit:confirm` только «Событие обновлено: … ✅» → меню админа. Рассылка — отдельным действием «Написать участникам» в manage-меню, не в confirm правки.

**Для in-app edit:** зеркалить паттерн **create** (опциональный промпт), а не текущий silent edit в боте. При bot-parity позже — добавить такой же промпт в edit FSM.

### 2. Путь create / edit для первого среза

- **Бот create/edit** — ок как старт.
- **In-app edit** — можно добавить следом.
- **In-app create** — **не обязателен** для первого среза.

### 3. Status model

Подтверждено: `draft` / `published` / `cancelled` как в ADR-014.

## Still deferred (не закрывать выдумкой)

### Owners vs propose (cross-link T-202 / ADR-016)

Создание как **внешний владелец** и **«предложить событие»** — разные jobs. Если вводим external owners: проще **снять** идею propose-form **или** гнать всё через admin review. **Глубокий дизайн отложить до времени реализации** — сейчас не строим. T-202 остаётся cancelled/deferred (concierge A); см. [T-202](T-202-propose-event.md) · [ADR-016](../decisions/016-defer-user-event-proposals.md).

Связанный открытый кусок permission matrix («владелец правит только свои или ещё чужие») — часть этой отложенной модели ownership; не фиксировать до реализации.
