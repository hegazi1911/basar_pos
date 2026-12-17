# basar_pos

Point-of-sale app for an optical store (بصار). Flutter, Arabic-first, RTL,
built as a tablet/desktop web app. The data layer sits behind repository
interfaces and runs on in-memory mock data; Supabase is wired in at the end as
one more implementation.

**Status: UI on mock data, Supabase repositories written.** `flutter build web`
succeeds in both modes and `flutter test` passes (three widget tests, including
a phone-width pass that checks for layout overflows). The live repositories
compile but have not been exercised against a seeded project yet: run
`supabase/002_seed.sql` first (see below).

## Run it

```bash
flutter pub get
flutter run -d chrome
```

Or build and serve the output:

```bash
flutter build web
python3 -m http.server 8080 --directory build/web
# then open http://localhost:8080
```

Sign in by picking a role (موظف مبيعات or مشرف الفرع) and then any four PIN
digits. The PIN is not checked yet: four digits sign you in as the first seeded
account for that role, and "أدخل رمز الدخول التجريبي" opens the account list to
pick a specific one.

## Font and numbers

The app uses **IBM Plex Sans Arabic**, bundled as four weights under
`assets/fonts/` and declared in `pubspec.yaml`, so the web build never fetches a
font from the network. It is the default family and is set on the theme text
styles. Numbers are Latin digits with thousands separators (`18,420`), never
Arabic-Indic digits: `Num2.pounds` / `Num2.withCurrency` do the formatting for
the dashboard and the tables, `Fmt.money` keeps the two-decimal form for
receipts and line items.

## Layout

- **Right-hand sidebar**: لوحة الإدارة، إنشاء طلب العميل، إدارة الوردية،
  المصروفات، إدخال المخزون، إدارة الأسعار، فريق العمل، التقارير.
- **Top bar**: بصار with the page name under it, the date, the shift pill
  (الوردية مفتوحة / مقفولة) and the outlined تسجيل الحضور button.
- **Sidebar bottom**: the signed-in employee with their role and the sign-out
  arrow.
- White cards on a light grey canvas, thin borders, soft shadows, dark green
  primary (`#0F5C4C`).

Breakpoints, so it also holds in a narrow browser:

| width | behaviour |
|---|---|
| ≥ 1000 px | full sidebar with labels |
| < 1000 px | sidebar collapses to a 76 px icon rail (labels on hover) |
| ≥ 980 px | order screen: basket panel beside the form |
| < 980 px | order screen: basket under the form |
| ≥ 1100 px | four KPI cards per row (2 at ≥ 620, 1 below) |
| ≥ 760 px | top bar adds the date next to the shop block |
| < 520 px | top bar shows the shift chip as a dot only |

## Screens

0. **تسجيل الدخول** - split screen: dark green brand panel on the right
   (headline, supporting line, three feature items) and the sign-in card on the
   left with the two role cards, four PIN boxes, the numeric keypad and the
   account picker. Below 980 px the green panel collapses and the card fills
   the screen.
1. **لوحة الإدارة / نظرة عامة** - page heading, four KPI cards in a row
   (صافى اليوم، إجمالى المصروفات، المحصّل، عدد الأوردرات) each with a tinted
   round icon, the label, the big number with a smaller ج.م suffix and a grey
   caption; then a 45/55 row with إدارة الوردية on the right (clock in a
   circle, الوردية صباحية · بدأت 09:00 ص, two light boxes for رصيد بداية
   الوردية and الرصيد المتوقع, and a red-tinted إغلاق الوردية) and أحدث
   العمليات on the left (status dot, label, time, signed amount); then
   إجراءات سريعة with five shortcuts: المشتريات، إدخال المخزون، إدارة المصروفات،
   فريق العمل، التقارير.
2. **إنشاء طلب العميل** - order number, three type cards (عدسات طبية /
   نظارات / خدمة إصلاح), customer name and phone, the prescription table
   (right and left eye × SPH, CYL, AXIS, ADD, PD), a frame grid with search
   (name, code, price, stock state), repair fields, notes, and the basket
   panel with quantities, discount, totals and إتمام الدفع.
3. **إتمام الدفع** (dialog) - customer, total, amount paid, remaining, طريقة
   الدفع (نقدى / بطاقة), receipt print and share toggles, confirm.
4. **إدارة الوردية** - shifts table (الدور، الموظف، وقت البدء، عهدة البداية،
   الرصيد المتوقع، الحالة) with إغلاق الوردية.
5. **إدارة اليومية** - one full-width card: title and subtitle on the right,
   a red-tinted إغلاق الوردية button top-left, and a plain table
   (الوردية، الموظف، وقت البدء، عهدة البداية، رصيد المتوقع) with grey headers
   and thin row separators.
6. **المشتريات** - every stock batch that came in, with supplier, model,
   category, count, total cost and date, plus the month's purchase total.
7. **المصروفات** - one card with the title and subtitle on the right and a
   solid إضافة مصروف button top-left, a filter row (تصنيفات المصروفات, then
   الكل، إيجار، كهرباء، صيانة، تسويق، أخرى and a dashed تصنيف جديد chip), and a
   plain table (البيان، التصنيف، المبلغ، التاريخ، بواسطة). Dates read
   اليوم 10:12 ص / أمس 06:30 م / 4 ديسمبر.
8. **إدخال المخزون** - two cards: the batch form (اسم المورد أو الجهة، الموديل،
   الفئة، الكمية، سعر الشراء) with إضافة الدفعة للمخزون and استيراد CSV, and
   حالة المخزون with a progress bar per category and a red low-stock line.
   Below, the full-width أحدث دفعات الإدخال table. CSV import opens a paste box
   (no file-picker plugin in this build): one batch per line as
   المورد,الموديل,الفئة,الكمية,سعر الشراء, and bad lines are skipped and counted.
9. **إدارة الأسعار** - one card with the price table (الفئة، البند، سعر البيع،
   التصنيف، آخر تحديث) and إضافة بند وتسعيره.
10. **فريق العمل** - one card with the team table (الموظف، الدور، الراتب،
   الوردية، الحالة) and إضافة موظف. الحالة is computed: يعمل الآن when the
   person has an open shift or is the signed-in user, نشط otherwise.
11. **التقارير** - an intro card, تقرير اليوم with a thermal-receipt export,
   الكشف الشهري الشامل with a CSV export, and ملخص الشهر with المبيعات،
   المصروفات، الرواتب and صافي الربح for the month.

## How it is put together

```
lib/main.dart                        entry, Arabic locale, RTL, theme
lib/app/app_scope.dart               AppServices + SessionController
lib/app/theme.dart                   palette and shared styles
lib/app/widgets.dart                 SurfaceCard, SectionTitle, KpiCard,
                                     AppTable, StatusPill, EmptyState
lib/app/format.dart                  money (piastres), dates, Arabic labels
lib/app/exports.dart                 receipt / daily report / CSV text builders

lib/data/models/models.dart          Staff, CatalogItem, prescriptions, Order,
                                     Expense, Shift, StockBatch, PriceEntry,
                                     TransactionEntry, reports
lib/data/repositories/repositories.dart
                                     Auth, Catalog, Orders, Expenses, Staff,
                                     Shift, Stock, Price, Reports contracts
lib/data/mock/                       seeded data and in-memory implementations

lib/features/shell/                  sidebar, top bar, page routing
lib/features/auth/                   mock sign-in
lib/features/dashboard/              لوحة الإدارة
lib/features/order/                  order screen, prescription table,
                                     frame grid, basket, payment dialog
lib/features/shifts/                 إدارة الوردية
lib/features/expenses/               المصروفات + expense dialog
lib/features/stock/                  إدخال المخزون
lib/features/prices/                 إدارة الأسعار
lib/features/team/                   فريق العمل
lib/features/reports/                التقارير

supabase/schema.sql                  reference schema for the wiring step
web/                                 Flutter web host page (lang="ar" dir="rtl")
```

Money is an `int` of piastres (1 EGP = 100 piastres) everywhere, so totals
never drift through floating point. `Fmt.money` formats it as `1,250.00 ج.م`.

## How the money is calculated

There is one calculator, `lib/data/calculations.dart` (`Figures`), and the
dashboard, the shift card, the reports screen and the transactions list all read
its output. No figure on a screen is typed in by hand.

| figure | definition |
|---|---|
| إجمالي المبيعات | sum of `orders.total` for orders created that day |
| المحصّل | sum of `orders.amountPaid` for those same orders |
| الآجل | المبيعات - المحصّل |
| إجمالي المصروفات | sum of `expenses.amount` dated that day |
| صافي اليوم | المبيعات - المصروفات (not المحصّل - المصروفات) |
| رصيد المتوقع للوردية | `openingCash` + the paid amounts of the orders created while that shift was open |
| عدد الأوردرات | count of that day's orders |
| الرواتب (شهري) | sum of the active staff's monthly salaries |
| صافي الربح (شهري) | مبيعات الشهر - مصروفات الشهر - الرواتب |
| متوسط الأوردر | المبيعات / عدد الأوردرات, 0 when there are no orders |

A shift's collected amount is never stored: `MockShiftRepository` works it out
from the orders inside the shift's window every time it is read, so closing a
shift or creating an order moves the expected balance on its own.

KPI captions come from the same data: the sales card shows the day's date, and
the expenses card shows a comparison with yesterday ("أقل 85% من أمس") only when
yesterday has expenses; otherwise the caption is empty. There are no
placeholder captions.

The mock seed is a small, consistent day: six orders today (two partly paid, one
unpaid), two expenses today, one open shift, and three orders plus two expenses
yesterday. Change the seed and every card follows.

## What is mock

Everything data-related. The mock repositories keep state in memory for the
life of the page: a new order, expense, staff member, price row or stock batch
shows up in the lists and the dashboard figures move, and all of it is gone on
reload. Reports are computed from the same mock orders and expenses, so the
numbers stay consistent with the tables.

Receipt printing and sharing are not connected to a printer or a share sheet:
both buttons put the receipt text on the clipboard and say so. The CSV export
copies CSV text (with a BOM, so Excel opens the Arabic columns correctly)
rather than downloading a file, because no file or share plugin is included
yet. The generated text is the real content a printer or a file will get.

## Wiring Supabase later

1. Run `supabase/schema.sql` on a Supabase project.
2. Write Supabase implementations of the interfaces in
   `lib/data/repositories/repositories.dart`.
3. Pass them in `main()` where the mock ones are constructed. No screen
   changes: nothing above `lib/data` knows where the data comes from.
4. `AuthRepository.accounts()` goes away; sign-in becomes email and password.

## Visual check

Three goldens at 1400x1000: the dashboard, المصروفات and إدارة اليومية.

`test/golden_dashboard_test.dart` renders the dashboard at 1400x1000 with the
bundled fonts loaded. It is skipped in a normal run because goldens depend on
the platform's text rendering. To regenerate the image:

```bash
flutter test --update-goldens --run-skipped test/golden_dashboard_test.dart
# then look at test/goldens/dashboard_1400x1000.png
```

## Notes for the next pass

- `flutter analyze` is clean of errors and warnings; the remaining infos are
  Flutter 3.50 deprecations (`package:flutter/material.dart` is deprecated in
  favour of `package:material_ui/material_ui.dart`, and `withOpacity` in favour
  of `withValues`). Worth one migration pass later, not now.
- The prescription table takes signed numbers for SPH/CYL and a whole number
  for AXIS; nothing validates ranges beyond that yet.
- No offline handling, no printing plugin, no file download, no Arabic display
  font (the system font is used).


## طباعة الإيصال (80mm)

- زر «طباعة» في شاشة الدفع (مفتاح طباعة الإيصال) وفي تفاصيل الأوردر بيفتح معاينة
  بعرض الورق 80mm، ومنها «طباعة» بتفتح نافذة الطباعة بتاعة المتصفح.
- المستند اللي بيتطبع مستند لوحده (iframe مخفي)، فيه `@page { size: 80mm auto;
  margin: 0 }`، فالنافذة مش بتشوف غير الإيصال، مفيش خلفيات ولا ألوان، والخط
  العربي هو نفسه خط التطبيق.
- مفيش أي حزمة أو plugin: المتصفح هو اللي بيطبع، والطابعة الحرارية بتتعامل معاه
  كطابعة عادية من نظام التشغيل.

## الصلاحيات في القايمة

- **موظف مبيعات**: بيدخل على «إنشاء طلب العميل» على طول، والقايمة فيها الشاشة دي
  و«أوردراتى». ده تنقّل في التطبيق فقط؛ سياسات قاعدة البيانات زي ما هي.
- «أوردراتى» بيعرض أوردرات الموظف نفسه (created_by)، وقراءة فقط: مفيش تغيير
  حالة ولا تعديل. التفاصيل فيها الروشتة ومواصفات العدسة وزرار «نسخ الإيصال».
- **مشرف الفرع**: كل الشاشات زي ما كانت.

## الطلبات (order tracking)

`الطلبات` in the sidebar lists every order the signed-in person may see, with
filters (اليوم / في المعمل / جاهز / تم التسليم / الكل), the workshop status, the
promised date and the remaining balance. `تفاصيل` opens the order with its
lines, lens specification, prescription and the buttons that move the status:

```
pending (مستني) → in_progress (جاري التنفيذ) → lab_ordered (في المعمل)
→ lab_received (وصل من المعمل) → ready (جاهز) → delivered (اتسلم)
```

`cancelled` is reachable from any state. "متأخر" is computed: the promised date
has passed and the order is not delivered yet.

The lens card on إنشاء طلب العميل stores نوع العدسة / معامل الانكسار / الطلاء /
الصبغة on the order line (`order_items.lens_type, lens_index, coating, tint`).

Every sold line with a stock item writes a `stock_movements` row
(delta = -quantity, reason 'sale', order_id); `stock_items.quantity` is kept as
the net by a trigger, so a return is another movement with reason 'return'.

## تعديل وحذف السعر

`إدارة الأسعار` has an edit and a delete action on every row.

- **تعديل** updates the item's price and name, and appends a `price_records`
  row, so the old price stays in the history and a past sale can still be
  explained. The list reloads from the database, so nothing on screen is stale.
- **حذف** asks for confirmation, then deletes the item. It refuses with an
  Arabic message when the item was ever sold, received in a batch, or moved in
  stock, because those records point at it. The database enforces the same rule
  (`stock_movements.stock_item_id` is `on delete restrict`), so a client that
  skips the app cannot erase the history either.

## نشر الموقع (Netlify)

Netlify serves the app from the site root, so the build has no `--base-href`:

```bash
flutter build web --release --dart-define=BASAR_LIVE=true
```

`netlify.toml` holds the publish directory (`build/web`), the build command,
the single-page fallback (`/* → /index.html 200`, so a refresh never 404s) and
no-cache headers for `index.html` and the service worker.

To publish without connecting the repo: build, then upload the `build/web`
folder (or a zip of it) at app.netlify.com/drop. The app has no path-based
routing, so the only URL it ever uses is `/`; the redirect only covers a
hand-typed address.

## Live data (Supabase)

The app ships with two sets of repositories behind the same interfaces:

* **mock** (default) — in-memory data in `lib/data/mock/`, no network. Used by
  the tests and for offline work on the UI.
* **live** — `lib/data/supabase/`, talking to the project in
  `lib/app/supabase_config.dart`.

```bash
flutter run -d chrome                                   # mock
flutter run -d chrome --dart-define=BASAR_LIVE=true      # live
flutter build web --release --dart-define=BASAR_LIVE=true
```

### One-time setup

1. Open the Supabase dashboard for project `zxnjtupggcilavoixptn`.
2. SQL editor → run `supabase/schema.sql` (already applied).
3. SQL editor → run `supabase/003_order_workflow.sql` (order tracking, lens
   specification, stock movements), then `supabase/002_seed.sql`. It creates the branch, three staff
   accounts and a handful of frames, lenses, services and an accessory.
   Creating auth users needs the service role key, which the app never holds,
   so this step is manual. The file is safe to re-run: it also repairs the
   `auth.users` token columns, which must be empty strings rather than NULL or
   every password grant fails with `Database error querying schema`.
4. Run the live app and sign in:

   ```bash
   flutter run -d chrome --dart-define=BASAR_LIVE=true
   ```

   | PIN | who | role |
   | --- | --- | --- |
   | `1111` | أحمد منصور | supervisor (مدير الفرع) |
   | `2222` | محمد السيد | employee (موظف مبيعات) |
   | `3333` | نورا خالد | employee (موظفة مبيعات) |

### How sign-in works

Supabase Auth, one account per person, and the PIN *is* the identity:

| input | value |
| --- | --- |
| email | `<pin>@basar.local` |
| password | `<pin>basar` (Supabase requires 6+ characters) |

`public.staff.id` is the auth user id, so `auth.uid()` in the row level
security policies and the staff row are the same person. The PIN keypad stays
as it is in the design; a wrong PIN simply fails the password grant. Four
digits is a kiosk code, not a real password: change the PINs before the shop
opens, and move to longer codes when the keypad grows.

Nothing in `schema.sql` was weakened: anon still has no table grants, and every
policy still keys off `auth.uid()`.
