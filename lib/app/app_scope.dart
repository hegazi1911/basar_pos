import 'package:flutter/material.dart';

import '../data/models/models.dart';
import '../data/repositories/repositories.dart';

/// The repository implementations the app runs on, plus who is signed in.
///
/// Everything above this layer only knows the interfaces in
/// lib/data/repositories/repositories.dart. Wiring Supabase later means
/// building a second set of implementations and passing them here.
class AppServices {
  AppServices({
    required this.auth,
    required this.catalog,
    required this.orders,
    required this.expenses,
    required this.staff,
    required this.shifts,
    required this.stock,
    required this.prices,
    required this.reports,
  });

  final AuthRepository auth;
  final CatalogRepository catalog;
  final OrdersRepository orders;
  final ExpensesRepository expenses;
  final StaffRepository staff;
  final ShiftRepository shifts;
  final StockRepository stock;
  final PriceRepository prices;
  final ReportsRepository reports;

  final SessionController session = SessionController();
}

class SessionController extends ChangeNotifier {
  Staff? _staff;

  Staff? get staff => _staff;

  bool get isSignedIn => _staff != null;

  bool get isSupervisor => _staff?.isSupervisor ?? false;

  void setStaff(Staff? staff) {
    _staff = staff;
    notifyListeners();
  }
}

/// Reaches the services from any screen: `AppScope.of(context)`.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.services,
    required super.child,
  });

  final AppServices services;

  static AppServices of(BuildContext context) {
    final AppScope? scope =
        context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => oldWidget.services != services;
}
