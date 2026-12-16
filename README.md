# basar_pos

Point-of-sale app for an optical store (بصار). Flutter, Arabic-first, RTL,
built as a tablet/desktop web app. The data layer sits behind repository
interfaces and runs on in-memory mock data; Supabase is wired in at the end as
one more implementation.

**Status: UI build on mock data.** `flutter build web` succeeds and
`flutter test` passes (three widget tests, including a phone-width pass that
checks for layout overflows). The layout has not been looked at in a real
browser yet, and nothing is connected to a database.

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
5. **المشتريات** - every stock batch that came in, with supplier, model,
   category, count, total cost and date, plus the month's purchase total.
6. **المصروفات** - category filter chips (تسويق، كهرباء، صيانة، إيجار، أخرى،
   تصنيف جديد), إضافة مصروف, and the expenses table.
7. **إدخال المخزون** - batch form (المورد، الموديل، الفئة، الكمية، سعر الشراء،
   الخصم، الإجمالي), stock status with a progress bar per category and a
   low-stock warning, and أحدث دفعات الإدخال.
8. **إدارة الأسعار** - price table (البند، التصنيف، سعر البيع، آخر تحديث) and
   إضافة بند وتسعيره.
9. **فريق العمل** - table (الموظف، الدور، الراتب، الوردية، الحالة) and
   إضافة موظف.
10. **التقارير** - تقرير اليوم with a thermal-receipt export, الكشف الشهري
   الشامل with a CSV export, and the monthly figures.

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

## What is mock

The mock seed is arranged so the dashboard reads like the design: 24 orders
today, 20,600 in sales, 16,240 collected, 2,180 in expenses, and the three
newest movements are +1,270 مكتبة النخبة, -180 مصروف توصيل and +650 عميلات لو
فات. `صافي اليوم` is sales minus expenses (18,420); the two small captions
under the KPI numbers (12/14 and مقارنة بـ 5) come from the mock report as
placeholder comparisons and are the first thing to replace with a real
day-over-day figure.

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
