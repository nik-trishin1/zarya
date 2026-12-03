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
- **2026-12-03 (Nikita):** desirable for near-term after UX-event-actions + T-302, but **business-logic design first** — close OPEN QUESTIONS below before enqueue / split. Do not invent answers.

## ADR-014 `status` — plain Russian (quote the ADR)

В ADR-014 поле **`status`** — это жизненный цикл события в БД (`VARCHAR(20)`, default `'published'`). Допустимые значения (дословно из ADR):

> Values: `draft` (pending approval), `published`, `cancelled`

По-русски:

- **`draft`** — черновик, ждёт одобрения админа (ещё не опубликовано; в permission matrix: «View draft event»).
- **`published`** — опубликовано (значение по умолчанию; видно в публичном списке).
- **`cancelled`** — отменено (`status → cancelled`; публичный список исключает cancelled; на Home — серый оверлей / бейдж «Отменено»).

Связанные действия из ADR: approve черновика → publish + announcement; cancel → broadcast зарегистрированным.

## OPEN QUESTIONS (business logic — unanswered)

Перед разрезом на child tickets и factory enqueue закрыть с продуктом. **Не выдумывать ответы.**

1. **Уведомления при правке:** при изменении каких полей зарегистрированные получают апдейт — **автоматически** или админ получает **промпт**, слать ли announce?
2. **Кого можно править:** владелец редактирует **только свои** события или также **чужие**?
3. **Путь создания:** как владелец **создаёт** событие — только бот / create в Mini App / propose-flow?
4. Подтвердить понимание **`status`** выше (draft / published / cancelled) перед реализацией модели.
