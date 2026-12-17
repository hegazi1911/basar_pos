// Renders the dashboard to a PNG so the layout can be checked against the
// design. It is skipped in a normal `flutter test` run because golden images
// are sensitive to the platform's text rendering.
//
// Regenerate with:
//   flutter test --update-goldens test/golden_dashboard_test.dart
//
// and then look at test/goldens/dashboard_1400x1000.png.

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Size;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:basar_pos/app/app_scope.dart';
import 'package:basar_pos/data/mock/mock_extra_repositories.dart';
import 'package:basar_pos/data/mock/mock_repositories.dart';
import 'package:basar_pos/main.dart';

AppServices _services() {
  final MockOrdersRepository orders = MockOrdersRepository();
  final MockExpensesRepository expenses = MockExpensesRepository();
  final MockStaffRepository staff = MockStaffRepository();
  return AppServices(
    auth: MockAuthRepository(),
    catalog: MockCatalogRepository(),
    orders: orders,
    expenses: expenses,
    staff: staff,
    shifts: MockShiftRepository(orders: orders),
    stock: MockStockRepository(),
    prices: MockPriceRepository(),
    reports: MockReportsRepository(
          orders: orders,
          expenses: expenses,
          staff: staff,
        ),
  );
}

Future<void> _loadFont() async {
  final FontLoader loader = FontLoader('IBM Plex Sans Arabic');
  for (final String weight in <String>[
    'Regular',
    'Medium',
    'SemiBold',
    'Bold',
  ]) {
    final File file =
        File('assets/fonts/IBMPlexSansArabic-$weight.ttf');
    loader.addFont(
      Future<ByteData>.value(
        ByteData.sublistView(Uint8List.fromList(file.readAsBytesSync())),
      ),
    );
  }
  await loader.load();

  // The Material icon font, so the icons show up in the render too.
  final Directory icons = Directory(
    '/tmp/sdk/flutter/bin/cache/artifacts/material_fonts',
  );
  if (icons.existsSync()) {
    final FontLoader iconLoader = FontLoader('MaterialIcons');
    iconLoader.addFont(
      Future<ByteData>.value(
        ByteData.sublistView(
          Uint8List.fromList(
            File('${icons.path}/MaterialIcons-Regular.otf').readAsBytesSync(),
          ),
        ),
      ),
    );
    await iconLoader.load();
  }
}

Future<void> _signInEmployee(WidgetTester tester) async {
  await tester.tap(find.text('موظف مبيعات'));
  await tester.pump();
  for (int i = 0; i < 4; i++) {
    await tester.tap(find.text('2').first);
    await tester.pump();
  }
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.tap(find.text('مشرف الفرع'));
  await tester.pump();
  for (int i = 0; i < 4; i++) {
    await tester.tap(find.text('1').first);
    await tester.pump();
  }
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  testWidgets(
    'dashboard renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();

      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signIn(tester);

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/dashboard_1400x1000.png'),
      );
    },
    skip: true,
  );

  testWidgets(
    'المصروفات renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();

      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signIn(tester);
      await tester.tap(find.text('المصروفات'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 600));

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/expenses_1400x1000.png'),
      );
    },
    skip: true,
  );

  testWidgets(
    'إدارة اليومية renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();

      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signIn(tester);
      await tester.tap(find.text('إدارة اليومية'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 600));

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/shifts_1400x1000.png'),
      );
    },
    skip: true,
  );
  testWidgets(
    'فريق العمل renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signIn(tester);
      await tester.tap(find.text('فريق العمل').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 600));

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/team_1400x1000.png'),
      );
    },
    skip: true,
  );

  testWidgets(
    'التقارير renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signIn(tester);
      await tester.tap(find.text('التقارير').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 600));

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/reports_1400x1000.png'),
      );
    },
    skip: true,
  );

  testWidgets(
    'إدخال المخزون renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signIn(tester);
      await tester.tap(find.text('إدخال المخزون').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 600));

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/stock_1400x1000.png'),
      );
    },
    skip: true,
  );

  testWidgets(
    'إدارة الأسعار renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signIn(tester);
      await tester.tap(find.text('إدارة الأسعار').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 600));

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/prices_1400x1000.png'),
      );
    },
    skip: true,
  );

  testWidgets(
    'الطلبات renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signIn(tester);
      await tester.tap(find.text('الطلبات').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/orders_1400x1000.png'),
      );
    },
    skip: true,
  );

  testWidgets(
    'تفاصيل الأوردر renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signIn(tester);
      await tester.tap(find.text('الطلبات').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('تفاصيل').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/order_detail_1400x1000.png'),
      );
    },
    skip: true,
  );

  testWidgets(
    'إنشاء طلب العميل renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signIn(tester);
      await tester.tap(find.text('إنشاء طلب العميل').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/order_page_1400x1000.png'),
      );
    },
    skip: true,
  );

  testWidgets(
    'إدارة الأسعار بعد تعديل وحذف renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signIn(tester);
      await tester.tap(find.text('إدارة الأسعار').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));

      // تعديل سعر أول بند
      await tester.tap(find.byTooltip('تعديل السعر').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(2), '975');
      await tester.pumpAndSettle();
      await tester.tap(find.text('حفظ التعديل'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));

      // حذف آخر بند مع التأكيد
      await tester.tap(find.byTooltip('حذف البند').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('حذف'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/prices_edited_1400x1000.png'),
      );
    },
    skip: true,
  );

  testWidgets(
    'شاشة الموظف بعد الدخول renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signInEmployee(tester);

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/employee_view_1400x1000.png'),
      );
    },
    skip: true,
  );

  testWidgets(
    'أوردراتى للموظف renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signInEmployee(tester);
      await tester.tap(find.text('أوردراتى').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/my_orders_1400x1000.png'),
      );
    },
    skip: true,
  );

  testWidgets(
    'تفاصيل أوردر الموظف renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signInEmployee(tester);
      await tester.tap(find.text('أوردراتى').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('تفاصيل').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/my_order_detail_1400x1000.png'),
      );
    },
    skip: true,
  );

  testWidgets(
    'معاينة الإيصال renders at 1400x1000',
    (WidgetTester tester) async {
      await _loadFont();
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(BasarApp(services: _services()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await _signIn(tester);
      await tester.tap(find.text('الطلبات').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('تفاصيل').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('طباعة الإيصال'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 400));

      await expectLater(
        find.byType(BasarApp),
        matchesGoldenFile('goldens/receipt_preview_1400x1000.png'),
      );
    },
    skip: true,
  );
}
