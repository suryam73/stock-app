# ClothStock: rules for the AI developer

## Product
ClothStock is an Android app (Flutter) for a small clothing resale business. Two owners (sister and husband) buy clothes in bulk and sell from a car, at houses and in markets, often serving 10+ customers at the same moment. Users know clothes, not software. They need: very fast selling, many open customer bills at once, bulk stock entry, true profit from real purchase cost, flexible selling prices, returns, pay-later balances, expenses, reports, offline work, and shared data on two phones.

## Hard rules: 100 percent free
- Flutter + Dart. Drift (SQLite) is the local source of truth. Riverpod + go_router.
- Firebase SPARK plan only (no card, never Blaze). Firestore limits: 1 GiB, 20K writes/day, 50K reads/day, 20K deletes/day. Stay under 25 percent.
- Do NOT use: Cloud Functions, Cloud Storage for Firebase, phone/SMS auth, or any paid API or package.
- Auth: Firebase email + password (optional Google sign-in).
- Photos stay on the phone only (compressed). Receipts/reports: `pdf` + `share_plus`. Backups: manual JSON/CSV export plus automatic daily local copy.
- Distribution: release APK shared by WhatsApp/Drive, or Firebase App Distribution.
- Reuse packages already in pubspec.yaml before adding new ones.

## How you must work
1. Inspect first. Check Flutter/Dart versions, folder layout, state management, Drift, Firebase setup, auth, sync, theme, reusable widgets. Preserve working code and conventions. Never rewrite what works.
2. Write docs/PLAN.md, then STOP for approval. Work one phase at a time.
3. Each phase ends with: dart format, flutter analyze (clean), all tests green, debug APK builds, and a report: features done, files changed, test results, known gaps, decisions needed.
4. Never say done while tests fail or a listed feature is missing.
5. No demo data in production code (seed only in tests or a debug menu).
6. If a business rule is unclear, ask. Do not guess about money.
7. Keep this file and docs/PLAN.md up to date after every phase.

## Architecture
lib/core (theme, money, ids, clock, l10n helpers) | lib/data/db (Drift tables, DAOs, migrations) | lib/data/remote | lib/data/repos | lib/data/sync (outbox, pull cursor, apply-remote, reconciliation) | lib/domain (PURE Dart money logic, no Flutter imports) | lib/features/{sell,stock,today,more,settings} | lib/l10n (app_en.arb, app_ta.arb) | test/ | integration_test/.
Widgets never calculate money. Controllers call repositories and domain services. Sale creation + stock deduction + payment is ONE Drift transaction. Use migrations. Add foreign keys and indexes.

## Data (money = integer paise; times = UTC ms)
Every table: id (UUID made on device), created_at, updated_at, deleted_at, device_id, sync_status.
Tables: business, app_user(uid, role owner|helper, permissions), product, variant(size, colour, default_price, photo_path local only), supplier, purchase(extra_cost), batch(purchase_id, variant_id, qty_in, unit_cost landed), stock_movement(type, qty_delta, ref_type, ref_id), customer, sale(bill_no, customer_name), sale_item(name_snapshot, unit_price), sale_item_allocation(batch_id, qty, unit_cost, returned_qty), payment(kind sale|collect|refund, method cash|upi), sales_return, return_item(condition good|damaged), expense, sync_queue, sync_state.
Movement types: purchase_in, sale_out, return_in, return_damaged, adjustment, sale_void. Stock on hand is DERIVED from movements.

## Business rules
1. FIFO by batch. At payment, take pieces from the oldest batch first and store every taken piece in sale_item_allocation with its cost. Same product bought at different costs = separate batches.
2. Price is flexible. Default price is only a suggestion. Store the actual price per sale item. Show profit or loss before confirming.
3. Below-cost sale: red warning with loss amount. Owner may continue. Helper only if permission 'Helper can sell below cost' is on.
4. No negative stock. Only an owner 'Count' correction can lower stock, via an adjustment movement.
5. Open bills reserve stock: available = stock minus pieces in all open bills. Real FIFO deduction happens only when a bill is paid.
6. Payments: cash, UPI, pay later, partial. Pay later needs a customer name. Owed = sale total - refunds - payments. Later collections add payment rows (kind collect).
7. Returns link to the sale item. Quantity cannot exceed sold minus returned. Good items go back to the same batches in reverse allocation order and their cost is reversed. Damaged items do not restore stock and their cost stays in cost of goods. Refund or exchange recorded. A return is never applied twice.
8. Undo: a sale with no returns can be cancelled right after payment; stock returns to the same batches (sale_void movement).
9. Gross profit = sales - refunds - cost of goods (cost of good returned items removed). Net profit = gross profit - expenses in the same period. Purchase extra cost is part of batch cost, never an expense.
10. Stock value = remaining qty x batch cost. Every stock change has a movement. Product edits never change old sales (snapshots).

## Golden tests (must pass exactly)
G1: batch A 10@75, B 10@90, sell 12@150 -> cost 930, sales 1800, gross profit 870, stock A0 B8.
G2: after G1 return 3 good -> refund 450, restore 2 to B and 1 to A, cost reversed 255, gross profit 675, stock A1 B10.
G3: then return 1 damaged -> refund 150, no stock restored, cost stays, written-off 75.
G4: sale 1000 paid 400, later collect 600 -> owed 600 then 0.
G5: cost 75, price 60 -> loss 15 per piece; helper blocked unless allowed.
G6: stock 8, bill 1 holds 5, bill 2 can take only 3 more.
G7: apply the same remote sale twice -> one sale, one set of movements.
G8: 20 pieces at 100 plus extra 200 -> landed unit cost 110.

## Sync (offline-first)
Every action writes rows + one outbox entry in the same transaction, idempotency key = entity id. A worker sends the outbox in batched writes (max 500) when online. Firestore: businesses/{bizId}/sales (one document per sale holding items, allocations, payments), returns, payments, purchases (with batches), adjustments, expenses, products, variants, customers, suppliers. Events are append-only. Master data is last-write-wins by updated_at with soft delete. Each document has server_ts; each phone keeps a cursor per collection and listens with where server_ts > cursor (never re-read everything). Applying remote data must be idempotent (derived ids, insert-or-ignore). If two phones sell the last piece offline, never delete either sale: create a reconciliation item and show a banner on Today; the owner fixes it with a Count. Security rules: allow read/write only if request.auth.uid is in a hardcoded list of the two uids (rule get() calls cost reads); event collections: no update or delete. Selling must never wait for sync. Show a pill: Saved or Offline, N waiting.

## UI design system
Principles: big, obvious, forgiving; plain shop words; one main action per screen; one-thumb use; tap instead of type.
Colours light/dark: background #F4F5FA/#10142B, card #FFFFFF/#1A2042, ink #1B1F4B/#ECEFFA, muted #565E82/#A9B2D2, line #D8DCEC/#2B3461, accent turmeric #F2A900 (ink text), hero #1B1F4B/#262E63, good #0B7A5C/#4ADE80, bad #B3261E/#FB923C, warning bg #FDECEB/#3A2418.
Type: Inter + Noto Sans Tamil, base 17sp, titles 21-22, main money number 32, tabular figures. Spacing 4/8/12/16. Radius 16. Touch targets 48dp, primary buttons 56dp. Contrast 4.5:1. Never colour alone. Text scale up to 200 percent. Simple motion only (sheet slide, press highlight). Respect system light/dark. Max content width 520dp on large screens.
Navigation: bottom bar Sell | Stock | Today | More. Sheets slide up for bill, price, payment, returns, spending, count. Sync pill top right.

SELL (start screen): shop name + sync pill. Bill tabs: horizontal chips, one per open customer bill (name or 'Bill 3', pieces, total) plus '+ New bill'; switching never loses items; 10+ open bills must stay fast. First-run tip card (3 steps) until first item. Search + category chips. Product tiles in a responsive grid (min 104dp): name, size+colour, default price, 'N left' or 'Out', colour strip, sorted by most sold. Tap = add 1. When in bill: yellow quantity badge + minus button on the tile. Out-of-stock tiles dimmed. Yellow bottom bar above the nav: 'Bill 2 - 3 pieces' left, total right; tap opens Bill sheet; hidden when empty.
BILL SHEET: bill name, optional customer name, one row per line (name, quantity stepper, price button 'Rs150 each (edit)', line total), red line 'Below your bought price: loss X' when needed, total (large), profit on this bill (owner or permitted helper), big 'Take payment', quiet 'Cancel this bill'. Closes if the last item is removed.
PRICE SHEET: big price, chips (default -50, -20, default, +20), keypad (1-9, 00, 0, backspace), Save. Any amount allowed.
PAYMENT SHEET: total on top; big choices Cash | UPI | Pay later. Cash: 'Customer gives' chips Exact, next 50, next 100, next 500, Other (keypad) and a prominent 'Give back X' card. UPI: exact. Pay later: name required, 'Paid now' Rs0 or Part payment, balance due in red. Below-cost warning (blocks helper without permission). Button 'Done - total'.
SALE DONE SHEET: large tick, bill number and total, Give back card again, primary 'Next customer', 'Share receipt' (WhatsApp text or PDF), 'Undo'.
STOCK: big '+ Add stock'. One card per product with total pieces; rows per size/colour: 'N left' (red + warning at or below low-stock number), 'Bought: 8 at 90 - Sell 200' (hidden from helpers without profit permission), bigger Add stock pre-filled) and 'Count' (owner only, stepper, writes adjustment). Recent changes list.
ADD STOCK (bulk, under 30 seconds): product name with autocomplete (picking existing pre-fills price, colour, type); colour and type optional; bought price and selling price per piece; 'Bought from' (remembers suppliers); size chips S, M, L, XL, XXL, Free: tap to select, each selected size shows minus, plus and '+5' for quantity; live summary 'N pieces - you pay X'; optional extra cost spread over pieces. Save creates or reuses one variant per size and one batch per size.
TODAY: period chips Today | This week | This month; hero 'Your profit' with sales and spent; tiles pieces sold, customers, stock worth, money to collect; 'Money to collect' grouped by name with 'Got paid' (full or partial via keypad); recent bills (tap to open); best sellers top 5; banner for reconciliation items.
BILL DETAIL / RETURNS: bill number, customer, date, paid. Each item 'Customer returned' -> quantity stepper, Good|Damaged, Money back|Exchange, 'Take back - X', then show 'Give back X'.
MORE: '+ Spend' (Fuel, Food, Parking, Loading, Other chips + keypad), recent spending, Settings (shop name, language English/Tamil, Owner/Helper, permission toggles: helper can sell below cost, helper can see profit, low-stock number), Phones and backup (offline/online, share backup, restore), account (sign in/out, invite second phone).
Plain words: batch -> 'Bought at X'; COGS -> 'Cost'; net profit -> 'Your profit'; receivable -> 'Money to collect'; adjustment -> 'Count'; variant -> size and colour; sync -> 'Saved'/'Offline, N waiting'.
States: friendly empty states with one button; skeleton loading; errors say what to do ('Saved on this phone, will send when internet returns'); confirm only destructive actions, prefer Undo; toasts 3 seconds, never hide the Give back amount in a toast.
Roles: Owner everything. Helper sells, makes bills, takes payments, views stock; by default cannot see cost or profit, sell below cost, count stock, edit purchases, settings or users. Hidden values show as dots.
Language: all text in ARB files (English + Tamil), no hardcoded strings, layouts must survive longer Tamil text. Starter Tamil: Sell விற்பனை, Stock இருப்பு, Today இன்று, More மேலும், Take payment பணம் வாங்கு, Cash ரொக்கம், Pay later பிறகு தருவார், Give back திருப்பிக் கொடு, Balance due பாக்கி, Done முடிந்தது, Add stock சரக்கு சேர், Bought price வாங்கிய விலை, Selling price விற்கும் விலை, Profit லாபம், Your profit உங்கள் லாபம், Money to collect வர வேண்டிய பணம், Got paid பணம் வந்தது, Customer returned வாடிக்கையாளர் திருப்பினார், Undo திரும்பப்பெறு, Spend செலவு, Settings அமைப்புகள், Next customer அடுத்த வாடிக்கையாளர் (needs native review).

## Tests
Unit (domain): landed cost, FIFO, flexible price, profit/loss, partial payments, returns (good, damaged, no double return), reservations across open bills, adjustments, undo, G1-G8. Repository: sale creation is one transaction and rolls back on failure. Sync: idempotent apply, outbox retry never duplicates, two simulated devices selling offline then syncing incl. last-piece conflict. Widget: tap-to-add, bill tabs keep items, keypad, give-back amount, Tamil without overflow. Integration: purchase -> sale -> return; pay later -> collect; two-device sync. Verify numbers against hand calculations.

## Reference
docs/reference/clothstock-easy.html is the behaviour and look reference. Build the real app in Flutter; do not wrap the HTML. If this file and the prototype disagree, this file wins; ask when unsure.
