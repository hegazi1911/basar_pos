import 'dart:ui' show Size;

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

/// Taps a role card, then four keypad digits, which signs in.
Future<void> _signIn(WidgetTester tester, String roleLabel) async {
  await tester.tap(find.text(roleLabel));
  await tester.pump();
  for (int i = 0; i < 4; i++) {
    await tester.tap(find.text('1').first);
    await tester.pump();
  }
  await tester.pumpAndSettle();
  // The screen the shell lands on loads its own data after sign-in.
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  testWidgets('the sign-in screen shows the role cards and the keypad', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(BasarApp(services: _services()));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('تسجيل الدخول'), findsWidgets);
    expect(find.text('موظف مبيعات'), findsWidgets);
    expect(find.text('مشرف الفرع'), findsWidgets);
    expect(find.text('رمز الدخول'), findsWidgets);
    expect(find.text('مسح'), findsWidgets);
  });

  testWidgets('a PIN signs in at tablet width and opens the sidebar', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(BasarApp(services: _services()));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));

    await _signIn(tester, 'مشرف الفرع');

    expect(find.text('لوحة الإدارة'), findsWidgets);
    expect(find.text('إدارة الوردية'), findsWidgets);
    expect(find.text('إجراءات سريعة'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the sign-in and the shell hold together at phone width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(BasarApp(services: _services()));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);

    await _signIn(tester, 'موظف مبيعات');

    expect(tester.takeException(), isNull);
  });
}
