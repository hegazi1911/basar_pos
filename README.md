# basar_pos

Point-of-sale app for an optical store (بصار). Flutter front end, Arabic-first
UI, RTL. The data layer sits behind repository interfaces and runs on in-memory
mock data; Supabase is wired in at the end, as one more implementation.

**Status: UI-first build, not run or tested.** There was no Flutter SDK on the
machine that wrote this, so nothing here has been compiled or launched. The
code is written to be conventional and readable; expect to fix small things on
the first `flutter run`.

## Run it

```bash
flutter pub get
flutter run
```

No backend, no keys, no setup. Every screen has seeded data.

## How it is put together

```
lib/main.dart                        app entry, Arabic locale, RTL, theme
lib/app/app_scope.dart               AppServices + SessionController (InheritedWidget)
lib/app/theme.dart                   colours, rounded inputs, button sizes
lib/app/widgets.dart                 SurfaceCard, SectionTitle, StatusPill, EmptyState
lib/app/format.dart                  money (piastres), dates, Arabic labels

lib/data/models/models.dart          Staff, CatalogItem, EyePrescription, Prescription,
                                     OrderLine, RepairDetails, Order, SalesSummary
lib/data/repositories/repositories.dart
                                     the contracts: AuthRepository, CatalogRepository,
                                     OrdersRepository, plus OrderDraft / PaymentResult
lib/data/mock/mock_data.dart         seeded staff, catalog and orders
lib/data/mock/mock_repositories.dart the in-memory implementations

lib/features/auth/role_picker_page.dart   mock sign-in (pick a staff account)
lib/features/home/home_shell.dart         tabs: orders / new order / supervisor
lib/features/pos/pos_page.dart            the POS flow
lib/features/pos/eye_fields.dart          SPH, CYL, AXIS, ADD, PD per eye
lib/features/pos/frame_picker.dart        choose a frame model from stock
lib/features/pos/line_items_card.dart     basket with quantity steppers
lib/features/pos/payment_sheet.dart       pay in full / part / later
lib/features/orders/orders_page.dart      order list
lib/features/orders/order_detail_page.dart order detail, status, payment
lib/features/supervisor/supervisor_page.dart today's numbers + every order

supabase/schema.sql                  reference schema for the wiring step (unused for now)
```

Money is an `int` of piastres (1 EGP = 100 piastres) everywhere, so totals never
drift through floating point. `Fmt.money` formats it as `1,250.00 ج.م`.

## Screens

- **Sign in (mock).** Pick one of three seeded accounts: a supervisor and two
  employees. This is the screen that becomes a real Supabase email/password form.
- **Orders.** The list the repository returns for the signed-in person: their
  own orders for an employee, every order for a supervisor. Tap for detail.
- **New order (POS).** Customer name and phone; order type (عدسات طبية /
  نضارة / تصليح); then:
  - lenses: pick a lens type and fill SPH, CYL, AXIS, ADD, PD for each eye,
    plus prescription notes;
  - frames: pick a frame model from stock, with search;
  - repair: glasses type, delivery date, fault, notes, plus a repair service;
  then the basket (quantity, remove), a discount field, the total, and
  **تحصيل** (take payment: full, part, or later) or **حفظ** (save unpaid).
- **Order detail.** Items, prescription per eye, repair details, totals paid and
  remaining, change status, take payment.
- **Supervisor.** Today's sales, collected, order count, orders still open, and
  every order in the store.

## What is mock

Everything. `MockOrdersRepository`, `MockCatalogRepository` and
`MockAuthRepository` keep state in memory for the life of the app process:
orders you create appear in the list and disappear on restart, payments are not
real, and the supervisor totals are computed from the seeded orders.

`MockOrdersRepository.listOrders` already enforces the role rule (own orders
versus all orders), and `summaryForDay` computes the day's numbers, so the
screens and the rule are both exercised before a backend exists.

## Wiring Supabase later

1. Run `supabase/schema.sql` on a Supabase project (it already has the tables,
   triggers and row level security for staff, branches, shifts, orders,
   order_items, lens_prescriptions, repairs, stock_items, frames, stock_batches,
   price_records, expenses).
2. Write `SupabaseAuthRepository`, `SupabaseCatalogRepository` and
   `SupabaseOrdersRepository` implementing the same three interfaces.
3. Pass them in `main()` where the mock ones are constructed today. No screen
   changes: nothing above `lib/data` knows where the data comes from.
4. `AuthRepository.accounts()` goes away; sign-in becomes email and password.

## Not built yet

- Stock intake with CSV import, price management, staff, branches, shifts and
  expenses screens, daily and monthly reports (the schema has the tables).
- Receipt printing or sharing, offline queueing, barcode scanning.
- Tests, and a first run on a phone.
