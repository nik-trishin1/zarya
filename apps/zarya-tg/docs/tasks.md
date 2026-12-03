# zarya — Task Backlog

> Refreshed 2026-12-03. Done history: [`tasks-archive.md`](tasks-archive.md). Tickets: [`docs/tickets/`](tickets/). Process: [`process/ai-factory/`](../../../process/ai-factory/).

## Status Legend

`[ ]` Not started · `[~]` In progress · `[x]` Done · `[-]` Blocked / cancelled

**DoR** = Definition of Ready (`process/ai-factory/DEFINITION_OF_READY.md`): approved Human summary + linked ADR/spec + verifiable AC.

---

## Near-term (plain)

Что делаем сейчас и сразу после — без кодов в заголовках. Коды тикетов только в скобках, один раз.

1. **Пилот с друзьями** — влить pilot-kit (если PR #52 ещё открыт), проверить среду, пройти e2e, позвать 3–5 человек (iOS + Android), собрать баги по шаблону, к ~20 только после зелёной волны 1. См. [`launch-ops-checklist.md`](launch-ops-checklist.md).
2. **Кнопки на странице события** — одно место для действий: либо липкая панель снизу, либо блок выше описания; **не оба сразу**. Нужен Human summary (выбор layout). См. строку ниже.
3. **Потом (парковка):** дублировать событие из архива (**T-302**); владение и правка событий в приложении — сначала разрезать на части (**T-301**); категории и фильтры (**T-204**); аналитика админа (**T-206**); коды доступа / «круг» — только после ADR, сейчас не трогаем (**T-201**); система инвайтов (**T-303**); публичный веб zarya.org — отложено (**T-304**); почти-полные места для «Подумаю» — низкий приоритет (**T-212**).

---

## Open backlog (review this)

Ordered for product triage — not a factory queue. Nothing below is factory-ready until DoR = yes.

### Ready for factory (DoR met)

| ID | Title | Notes | Links |
|----|-------|-------|-------|

### Low priority (later)

| ID | Title | Notes | Links |
|----|-------|-------|-------|
| **T-212** | Almost-full nudge for maybe RSVPs | When seats nearly gone, DM maybe users («Места почти закончились — присоединяйся»). Deferred capacity urgency from T-211. | backlog stub below |

### Needs Human summary approve (ADR exists / UX)

| ID | Title | Blocker | Links |
|----|-------|---------|-------|
| **UX-event-actions** | Event page actions — one placement | Human summary must pick **either** sticky bottom bar **or** actions above description — **not both** (Nikita 2026-12-03). Prefer sticky for thumb reach / long descriptions. Layout-only; ADR-024 locks stay (no MainButton, ghost cancel, two RSVP circles). | near-term · no ticket file yet |
| **T-302** | Admin event duplication | Approve (may need thin ADR addendum) | [ticket](tickets/T-302-event-duplication.md) · [ADR-014](decisions/014-event-ownership-and-inline-editing.md) |

### Needs split / more design before enqueue

| ID | Title | Blocker | Links |
|----|-------|---------|-------|
| **T-301** | Event ownership + in-app admin editing | Split into child tickets; ADR-014 exists | [ticket](tickets/T-301-event-ownership-editing.md) · [ADR-014](decisions/014-event-ownership-and-inline-editing.md) |

### Needs ADR (not Ready)

| ID | Title | Missing | Links |
|----|-------|---------|-------|
| **T-204** | Event categories + filter chips | Category ADR | [ticket](tickets/T-204-event-categories.md) |
| **T-206** | Admin analytics dashboard | Metrics + channel ADR | [ticket](tickets/T-206-analytics-dashboard.md) |
| **T-201** | Access codes (circle tier) | ADR-015 (after ADR-020 groups) | [ticket](tickets/T-201-access-codes.md) |
| **T-303** | Invite system | Invite ADR | [ticket](tickets/T-303-invite-system.md) |
| **T-304** | Public web version (zarya.org) | Web ADR; **deferred** (not this iteration) | [ticket](tickets/T-304-web-version.md) |

### Cancelled

| ID | Title | Reason | Links |
|----|-------|--------|-------|
| **T-202** | Propose your own event | Deferred until demand — concierge A (ADR-016); no Mini App form / drafts / approve pipeline | [ticket](tickets/T-202-propose-event.md) · [ADR-016](decisions/016-defer-user-event-proposals.md) |
| **T-205** | English i18n | Russian-only (ADR-003) | [ticket](tickets/T-205-english-i18n.md) |

### Ops / launch (Phase 4 leftovers)

Tracked in [`launch-ops-checklist.md`](launch-ops-checklist.md) (Railway CI vars, webhook, deploy health, e2e, 20-user pilot, `factory-implement` automation).

---

## Recently shipped

Full history in [`tasks-archive.md`](tasks-archive.md). Latest: T-213 / T-214 / T-215 (PR #28), link-qr v1 (PR #36).

---

## Suggested next product decisions

1. Finish pilot track (PR #52 → e2e → wave 1) before product bets.
2. **UX-event-actions** Human summary — sticky **or** above-description (one only); then **T-302** event duplication approve.
3. Whether **T-301** ownership/edit is next Iteration 3 priority (split required).
4. Circle: notify-first pain → announce-audience (option B) may beat a new visibility tier; middle band exists → second `access_group` / announce-list **after** pilot only; **no T-201** without ADR.
5. Do **not** enqueue T-202 product work — deferred to concierge (ADR-016) until clear demand.
