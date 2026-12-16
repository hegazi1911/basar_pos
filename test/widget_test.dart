import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';

import 'package:basar_pos/app/app_scope.dart';
import 'package:basar_pos/data/mock/mock_extra_repositories.dart';
import 'package:basar_pos/data/mock/mock_repositories.dart';
import 'package:basar_pos/main.dart';

AppServices _services() {
  final MockOrdersRepository orders = MockOrdersRepository();
  final MockExpensesRepository expenses = MockExpensesRepository();
  return AppServices(
    auth: MockAuthRepository(),
    catalog: MockCatalogRepository(),
    orders: orders,
    expenses: expenses,
    staff: MockStaffRepository(),
    shifts: MockShiftRepository(),
    stock: MockStockRepository(),
    prices: MockPriceRepository(),
    reports: MockReportsRepository(orders: orders, expenses: expenses),
  );
}

void main() {
  testWidgets('the sign-in screen lists the mock accounts', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(BasarApp(services: _services()));
    await tester.pumpAndSettle();

    expect(find.text('بصار'), findsWidgets);
    expect(find.text('مصطفى كامل'), findsWidgets);
    expect(find.text('مشرف'), findsWidgets);
  });

  testWidgets('signing in at tablet width opens the sidebar', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(BasarApp(services: _services()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('أحمد حجازي').first);
    await tester.pumpAndSettle();

    expect(find.text('لوحة الإدارة'), findsWidgets);
    expect(find.text('الوردية'), findsWidgets);
    expect(find.text('إجراءات سريعة'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the shell holds together at phone width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(BasarApp(services: _services()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('أحمد حجازي').first);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
