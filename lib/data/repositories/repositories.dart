import '../models/models.dart';

/// The contracts the screens talk to. Swapping the mock data for Supabase
/// later means writing one more implementation of each interface; no screen
/// or widget changes.

class OrderDraft {
  const OrderDraft({
    required this.customerName,
    required this.customerPhone,
    required this.type,
    required this.lines,
    required this.discount,
    this.prescription,
    this.repair,
    this.notes = '',
    this.promisedAt,
  });

  final String customerName;
  final String customerPhone;
  final OrderType type;
  final List<OrderLine> lines;
  final int discount;
  final Prescription? prescription;
  final RepairDetails? repair;
  final String notes;
  final DateTime? promisedAt;

  int get subtotal =>
      lines.fold<int>(0, (int sum, OrderLine line) => sum + line.total);

  int get total {
    final int value = subtotal - discount;
    return value < 0 ? 0 : value;
  }
}

/// How an order is paid at the counter.
class PaymentResult {
  const PaymentResult({required this.state, required this.amountPaid});

  final PaymentState state;

  /// Amount handed over now, in piastres.
  final int amountPaid;

  static const PaymentResult later =
      PaymentResult(state: PaymentState.unpaid, amountPaid: 0);
}

abstract class AuthRepository {
  /// The accounts shown on the mock sign-in screen.
  Future<List<Staff>> accounts();

  Future<Staff> signIn(String staffId);

  /// Live sign-in: the PIN is the identity. The mock keeps any four digits
  /// working and picks the first account for the chosen role.
  Future<Staff> signInWithPin({required StaffRole role, required String pin});

  Future<void> signOut();
}

abstract class CatalogRepository {
  /// Lens types, frames, repair services and accessories.
  Future<List<CatalogItem>> items({CatalogKind? kind, String query = ''});

  Future<List<CatalogItem>> frames({String query = ''});

  Future<List<CatalogItem>> lensOptions();

  Future<List<CatalogItem>> repairServices();
}

abstract class OrdersRepository {
  /// An employee gets their own orders, a supervisor gets every order.
  Future<List<Order>> listOrders({required Staff viewer});

  Future<Order> getOrder(String orderId);

  Future<Order> createOrder(OrderDraft draft, {required Staff createdBy});

  /// The number the next order will get, for the order screen header.
  Future<int> nextOrderNo();

  Future<Order> updateStatus(String orderId, OrderStatus status);

  Future<Order> recordPayment(
    String orderId, {
    required PaymentState state,
    required int amountPaid,
  });

  Future<SalesSummary> summaryForDay(DateTime day);
}

abstract class ExpensesRepository {
  Future<List<Expense>> list({int limit = 50});

  Future<Expense> add({
    required String description,
    required String category,
    required int amount,
    required Staff enteredBy,
  });

  Future<int> totalForDay(DateTime day);
}

abstract class StaffRepository {
  Future<List<Staff>> list();

  Future<Staff> add({
    required String name,
    required StaffRole role,
    required int salary,
    required String shift,
  });
}

abstract class ReportsRepository {
  /// Money in and out for one day, newest first.
  Future<List<TransactionEntry>> recentTransactions({int limit = 8});

  Future<DailyReport> dailyReport(DateTime day);

  Future<MonthlySummary> monthlySummary(DateTime month);
}

abstract class ShiftRepository {
  Future<Shift> currentShift();

  /// Past and current shifts, newest first.
  Future<List<Shift>> history({int limit = 10});

  Future<Shift> openShift({
    required int openingCash,
    required Staff openedBy,
  });

  Future<Shift> closeShift();
}

abstract class StockRepository {
  Future<List<StockLevel>> levels();

  Future<List<StockBatch>> batches({int limit = 10});

  Future<StockBatch> addBatch({
    required String supplier,
    required String model,
    required String category,
    required int quantity,
    required int unitCost,
    required int discount,
  });
}

abstract class PriceRepository {
  Future<List<PriceEntry>> list();

  Future<PriceEntry> add({
    required String classification,
    required String name,
    required int salePrice,
    String category = '',
  });

  /// Changes an existing price. The old price stays in the history table, so
  /// a past sale can still be explained.
  Future<PriceEntry> update({
    required String id,
    required String classification,
    required String name,
    required int salePrice,
    String category = '',
  });

  /// Removes a price record. Refuses when the item has already been sold or
  /// received, so a past order never loses the thing it was made of.
  Future<void> remove(String id);
}
