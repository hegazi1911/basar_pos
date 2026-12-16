# basar_pos

Point-of-sale app for an optical store: Flutter front end, Supabase back end.

This is the **first skeleton**. It has a working shape (sign in, order list,
new order form, stock list) and a complete database schema with row level
security. It has **not been run or tested**: there was no Flutter SDK or
Supabase project available when it was written. Treat it as a starting point
that a developer runs and fixes on their own machine, not as a finished app.

## What is in here

```
pubspec.yaml            Flutter app, depends on supabase_flutter
analysis_options.yaml   flutter_lints
lib/main.dart           entry point, Supabase init, auth gate
lib/app_config.dart     SUPABASE_URL / SUPABASE_ANON_KEY from --dart-define
lib/format.dart         money / date / label helpers
lib/pages/sign_in_page.dart    email + password sign in
lib/pages/home_page.dart       app shell: tabs, role badge, sign out
lib/pages/orders_page.dart     order list (what you see depends on your role)
lib/pages/new_order_page.dart  create an order header
lib/pages/stock_page.dart      read-only stock list
supabase/schema.sql     all tables, triggers and row level security
```

## Setup

1. **Create the Supabase project.** New project at
   <https://supabase.com/dashboard>, pick a region close to the store, and keep
   the database password somewhere safe.

2. **Run the SQL.** Open the project's SQL editor, paste all of
   `supabase/schema.sql`, and run it once. It is not idempotent: on a fresh
   project it runs clean, but do not run it twice on the same database.

3. **Create the first user and staff row.** In *Authentication > Users*, add a
   user (email + password). Copy its UUID, then in the SQL editor:

   ```sql
   insert into public.branches (name) values ('Main branch');

   insert into public.staff (id, name, role, shift, salary)
   values ('<paste the auth user uuid>', 'Owner', 'supervisor', '09:00-17:00', 0);
   ```

   A staff row is required. Without one the app signs in but every list comes
   back empty, because the policies check `public.staff`.

4. **Add the app's keys.** From *Project Settings > API* take the project URL
   and the `anon` public key. They are passed at build time, so nothing is
   committed:

   ```bash
   flutter pub get

   flutter run \
     --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY
   ```

   Keep the same two `--dart-define` flags for `flutter build`. The anon key is
   public by design; the policies are what protect the data. The
   `service_role` key must never be put in the app.

5. `flutter run` on an emulator or a phone.

## Roles

The role lives in `public.staff.role` and is read by `security definer`
helpers (`is_supervisor()`, `can_access_order()`), so a client cannot grant
itself a role by sending different data.

| | employee | supervisor |
|---|---|---|
| orders | own orders only (`created_by = auth.uid()`) | all orders |
| order items, prescriptions, repairs | only on their own orders | all |
| stock, frames, batches, prices | read | read and write |
| shifts | own shifts | all shifts |
| expenses | own expenses, can add | all |
| staff, branches | own staff row | all, can manage |

## Data model

- `branches` - store locations.
- `staff` - one row per Supabase auth user: name, role, salary, shift, status.
- `shifts` - an employee's shift: start time, starting cash, closing balance.
- `orders` - customer name and phone, type (`prescription` / `frames` /
  `repair`), notes, status, subtotal, discount, total, payment state,
  `created_by`, `created_at`, plus a readable `order_no`.
- `order_items` - lines on an order; `line_total` is generated from quantity
  times unit price, and a trigger rolls the lines up into `orders.subtotal`.
- `lens_prescriptions` - one row per eye (right/left) with sph, cyl, axis,
  add, pd.
- `repairs` - glasses type, delivery date, fault, notes; one per order.
- `stock_items` - frames, lenses and accessories in one table: code, name,
  category, quantity, unit cost, sale price.
- `frames` - frame-specific details (brand, model, color, size, material),
  keyed to a `stock_items` row.
- `stock_batches` - deliveries of an item: quantity received, remaining, unit
  cost, supplier, date.
- `price_records` - append-only price history per item.
- `expenses` - category, description, amount, date, who entered it.

Money is `numeric(12,2)`, never floating point. `orders.total` is always
`subtotal - discount`, kept correct by a trigger so it cannot drift from the
discount.

## What is not built yet

- Adding order items, lens prescriptions and repairs from the UI (the tables
  and policies exist; the app only creates the order header).
- Order detail and edit screens, status changes, taking payment.
- Managing stock, batches and prices from the app (read only today).
- Shift open/close, cash reconciliation, expenses screen.
- Reports: daily sales, per-employee sales, stock value.
- Printing or sharing receipts, Arabic UI, offline handling.
- Tests, and a first `flutter run` on a real device.
