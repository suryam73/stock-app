# ClothStock — plan

Status: **Phase 0 done. Waiting for owner approval.** No feature code written.
Date: 2026-12-12.

## 1. Environment (checked)

| Item | Value |
|---|---|
| Flutter | 3.38.5 stable |
| Dart | 3.10.4 |
| Devices | Chrome 158, Edge 158, Windows desktop |
| Android build | not checked yet (`flutter doctor` not run) |
| Packages in pubspec | flutter_riverpod 3.3.2, go_router 17.5.0, drift, drift_flutter, intl, uuid, share_plus, firebase_core 5.1.0, firebase_auth 7.0.1, cloud_firestore 7.1.0, connectivity_plus, path_provider, file_picker |
| Missing packages | `pdf` (receipts/reports), `integration_test` (dev) |

## 2. What exists and can be reused

- **Theme and widgets**: `lib/core/theme/` (light/dark tokens, colours), `lib/core/widgets/cs_widgets.dart` (1,121 lines of shared widgets), `lib/core/util/ui.dart`. Close to the design system in AGENTS.md.
- **Database**: `lib/data/db/` — Drift schema v1 with `products`, `parties`, `bills`, `bill_items`, `payments`, `stock_moves`, `purchases`, `purchase_items`, `sync_meta`, `app_prefs`. Indexes and `PRAGMA foreign_keys` are on. Money is integer paise. Quantities are integer thousandths.
- **Repositories**: `inventory`, `sales`, `purchases`, `parties`, `reports`. `createSale` and `createReturn` already run in one `db.transaction`. Cost is snapshotted per bill line.
- **Screens**: sell (504 lines), checkout sheet (737), stock product form (455), bills list, bill detail with returns (575), payment sheet, dashboard (778), parties, onboarding language screen, app shell with 5 tabs.
- **Settings**: `AppSettings` + Drift-backed store (shop name, language, theme).
- **Strings**: `lib/core/l10n.dart` — one hand-written class with English and Tamil for every string, read through `context.l`.
- **Format helpers**: `lib/core/format.dart` (paise, dates, quantities).

## 3. What is missing or wrong (gaps against AGENTS.md)

Critical, blocks everything:

1. **The app is not wired.** `lib/main.dart` is still the default Flutter counter demo. There is no `ClothStockApp`, no `GoRouter`, no provider scope. All screens above are unreachable. `test/widget_test.dart` still tests the counter.
2. **Drift on web cannot start.** `web/sqlite3.wasm` and `web/drift_worker.js` are missing, so the database fails in Chrome. (Android is not affected.)
3. **No Firebase at all.** No `firebase_options.dart`, no `google-services.json`, no security rules, no auth code. `sync_meta` is a placeholder; there is no outbox, no pull cursor, no apply-remote, no reconciliation.

Data model does not match AGENTS.md (the biggest work item):

4. **No variants.** Product has one price and one `colorName`; no size/colour rows. AGENTS.md needs `variant(size, colour, default_price)`.
5. **No batches.** Product has a single `purchasePaise`. AGENTS.md needs `batch(purchase_id, variant_id, qty_in, unit_cost landed)`. Without batches, FIFO (G1), landed cost (G8) and true cost after returns (G2, G3) cannot be correct.
6. **No `sale_item_allocation`.** Returns cannot put good pieces back to the same batches or reverse their cost.
7. **No open-bill reservation (G6).** The cart lives in memory for one bill only. There are no bill tabs and no reservation of stock across open bills.
8. **No expenses table** (`expense`), so net profit is not possible.
9. **No `sync_queue` / `sync_state` / reconciliation item** tables.

Structure and process:

10. **No `lib/domain`.** Money math sits in repositories and widgets. AGENTS.md forbids money math in widgets.
11. **No ARB files.** Strings are in a Dart class, not `app_en.arb` / `app_ta.arb`.
12. **No tests** except the counter smoke test. G1–G8, repository, sync, widget and integration tests are all missing.
13. **No docs** (now added: `AGENTS.md`, `CLAUDE.md`, this plan, `docs/reference/README.md`).
14. **No release signing** config.
15. **Analyzer is not clean**: 37 issues, including 2 errors:
    - `lib/features/sell/checkout_sheet.dart:266` — `void Function()` passed where `ValueChanged<String>` is needed.
    - `lib/features/stock/product_form_screen.dart:156` — `L` has no `_` method.

## 4. Baseline command results (real output)

- `flutter analyze` → `37 issues found` (2 errors, ~12 warnings, rest info). Run time 118 s.
- `flutter test` → `+1: All tests passed!` (the default counter test only).
- `flutter run -d chrome` → builds and opens Chrome, but shows the counter demo, because `main.dart` is unwired.

## 5. Risks

- **Schema change is breaking.** Moving from product-level price to variants + batches changes most of `lib/data` and parts of the sell/stock/bill screens. If a phone already holds real data, it needs a migration. If no real data exists, I will replace schema v1 with v2 and keep the old code only where it still fits.
- **Files changed while I worked** (20:39–20:40 today, `lib/data/repositories/*`, `lib/data/providers.dart`). Someone or another tool may be editing this repo at the same time. Two editors will corrupt the work. Please confirm I am the only one.
- **Tamil layout and 200 % text** need a real device check; the analyzer cannot catch overflow.
- **Firestore read/write budget** must be measured, not guessed, in Phase 4.
- **Analyze is slow** (~2 min) on this machine; each phase check will take a few minutes.

## 6. Phase plan and acceptance checks

### Phase 1 — foundation
- Wire the app: `main.dart` → `ProviderScope` → `GoRouter` → `AppShell`; language gate; fix the 2 analyzer errors.
- Add `web/sqlite3.wasm` + `web/drift_worker.js` so the app runs in Chrome.
- Drift schema v2: `variant`, `batch`, `sale_item_allocation`, `expense`, `sync_queue`, `sync_state`, movement types from AGENTS.md, foreign keys, indexes, migration.
- `lib/domain`: pure Dart landed cost, FIFO allocation, pricing, profit, reservations. No Flutter imports.
- ARB files (en + ta) and generated localizations; keep the existing Tamil text.
- Add stock screen (bulk sizes, extra cost) and Stock screen with Count.
- Tests: G1–G8 plus repository rollback test.

Accept: G1–G8 pass exactly; `flutter analyze` clean; `flutter test` green; debug APK builds; app opens on Chrome and Android and can add stock.

### Phase 2 — selling
- Sell screen: bill tabs (10+ open), product grid, yellow bottom bar, bill/price/payment/done sheets, give-back card, undo, receipt share.
- Sale + stock deduction + payment in one transaction; open bills reserve stock (G6).
- Tests: widget tests for tap-to-add, tabs keep items, keypad, give-back; integration test purchase → sale.

Accept: one-item cash sale in about 3 taps; 10 open bills stay fast; G6 passes; no negative stock.

### Phase 3 — returns, dues, spending, Today
- Returns and exchanges (good/damaged, G2, G3), pay later and collections (G4), expenses, Today screen with period chips, money to collect, best sellers, helper permissions (hide cost/profit, block below-cost G5).

Accept: G2–G5 pass; helper cannot see cost or sell below cost; Today numbers match hand calculation.

### Phase 4 — Firebase sync
- Email/password auth, outbox in the same transaction, batched writes (max 500), cursor pull, idempotent apply (G7), reconciliation banner, security rules with the two uids, Saved/Offline pill.

Accept: G7 passes; duplicate send and kill-mid-send do not duplicate data; two simulated phones selling the last piece offline keep both sales and raise one reconciliation item; report shows reads/writes for a busy day under 25 % of Spark limits.

### Phase 5 — reports, backup, polish, release
- Reports (day/week/month, purchases, stock value, dues, returns, top sellers) with CSV and PDF export, backup/restore, empty/loading/error states, accessibility pass, signed release APK, `docs/KNOWN_LIMITS.md`.

Accept: release checklist in AGENTS.md passes; airplane-mode selling works; two-phone sync works; no paid service used.

## 7. Decisions needed from the owner

1. **Reference HTML**: `clothstock-easy.html` is not in the repo. Please save it to `docs/reference/` or give me the link. I cannot open the demo link from here.
2. **Existing data**: is any real shop data on a phone now? If no, I replace schema v1 with v2 (faster, cleaner). If yes, I write a migration.
3. **Who else edits this repo?** Files changed at 20:39–20:40 today. I need to be the only editor.
4. **Units**: AGENTS.md counts pieces. The current app also supports metres (`unit = m`). Keep metres, or pieces only?
5. **Tamil strings**: I plan to move the existing Tamil text into ARB files. A native speaker should review the starter list in AGENTS.md.
6. **Two Firebase uids** for the security rules: needed in Phase 4.
