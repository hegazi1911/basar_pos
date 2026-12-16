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

## Layout

- **Right-hand sidebar**: لوحة الإدارة، إنشاء طلب العميل، إدارة الوردية،
  المصروفات، إدخال المخزون، إدارة الأسعار، فريق العمل، التقارير.
- **Top bar**: shop name and branch, shift chip (الوردية مفتوحة / مقفولة),
  تسجيل حضور / انصراف, the signed-in employee chip, sign out.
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
| ≥ 880 px | top bar shows the shift chip; employee name from 720 px |

## Screens

0. **تسجيل الدخول** - split screen: dark green brand panel on the right
   (headline, supporting line, three feature items) and the sign-in card on the
   left with the two role cards, four PIN boxes, the numeric keypad and the
   account picker. Below 980 px the green panel collapses and the card fills
   the screen.
1. **لوحة الإدارة** - four KPI cards (صافى اليوم، إجمالى المصروفات، المحصّل،
   عدد الأوردرات), a shift card (رصيد بداية الوردية، المحصّل في الوردية،
   الرصيد المتوقع، إغلاق الوردية), أحدث العمليات with signed amounts, and
   إجراءات سريعة.
2. **إنشاء طلب العميل** - order number, three type cards (عدسات طبية /
   نظارات / خدمة إصلاح), customer name and phone, the prescription table
   (right and left eye × SPH, CYL, AXIS, ADD, PD), a frame grid with search
   (name, code, price, stock state), repair fields, notes, and the basket
   panel with quantities, discount, totals and إتمام الدفع.
3. **إتمام الدفع** (dialog) - customer, total, amount paid, remaining, طريقة
   الدفع (نقدى / بطاقة), receipt print and share toggles, confirm.
4. **إدارة الوردية** - shifts table (الدور، الموظف، وقت البدء، عهدة البداية،
   الرصيد المتوقع، الحالة) with إغلاق الوردية.
5. **المصروفات** - category filter chips (تسويق، كهرباء، صيانة، إيجار، أخرى،
   تصنيف جديد), إضافة مصروف, and the expenses table.
6. **إدخال المخزون** - batch form (المورد، الموديل، الفئة، الكمية، سعر الشراء،
   الخصم، الإجمالي), stock status with a progress bar per category and a
   low-stock warning, and أحدث دفعات الإدخال.
7. **إدارة الأسعار** - price table (البند، التصنيف، سعر البيع، آخر تحديث) and
   إضافة بند وتسعيره.
8. **فريق العمل** - table (الموظف، الدور، الراتب، الوردية، الحالة) and
   إضافة موظف.
9. **التقارير** - تقرير اليوم with a thermal-receipt export, الكشف الشهري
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

## Notes for the next pass

- `flutter analyze` is clean of errors and warnings; the remaining infos are
  Flutter 3.50 deprecations (`package:flutter/material.dart` is deprecated in
  favour of `package:material_ui/material_ui.dart`, and `withOpacity` in favour
  of `withValues`). Worth one migration pass later, not now.
- The prescription table takes signed numbers for SPH/CYL and a whole number
  for AXIS; nothing validates ranges beyond that yet.
- No offline handling, no printing plugin, no file download, no Arabic display
  font (the system font is used).
