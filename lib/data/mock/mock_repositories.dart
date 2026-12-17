import '../models/models.dart';
import '../repositories/repositories.dart';
import 'mock_data.dart';

/// In-memory implementations of the repository contracts. A short delay makes
/// the loading states behave like the real thing will.

const Duration _latency = Duration(milliseconds: 250);

class MockAuthRepository implements AuthRepository {
  Staff? _current;

  Staff? get currentStaff => _current;

  @override
  Future<List<Staff>> accounts() async {
    await Future<void>.delayed(_latency);
    return mockStaff;
  }

  @override
  Future<Staff> signIn(String staffId) async {
    await Future<void>.delayed(_latency);
    final Staff staff = mockStaff.firstWhere(
      (Staff item) => item.id == staffId,
      orElse: () => mockStaff.first,
    );
    _current = staff;
    return staff;
  }

  @override
  Future<Staff> signInWithPin({
    required StaffRole role,
    required String pin,
  }) async {
    await Future<void>.delayed(_latency);
    final Staff staff = mockStaff.firstWhere(
      (Staff item) => item.role == role,
      orElse: () => mockStaff.first,
    );
    _current = staff;
    return staff;
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    _current = null;
  }
}

class MockCatalogRepository implements CatalogRepository {
  @override
  Future<List<CatalogItem>> items({
    CatalogKind? kind,
    String query = '',
  }) async {
    await Future<void>.delayed(_latency);
    final String needle = query.trim();
    return mockCatalog.where((CatalogItem item) {
      if (kind != null && item.kind != kind) {
        return false;
      }
      if (needle.isEmpty) {
        return true;
      }
      final String haystack = '${item.name} ${item.brand} ${item.code} '
          '${item.category} ${item.color}';
      return haystack.contains(needle);
    }).toList(growable: false);
  }

  @override
  Future<List<CatalogItem>> frames({String query = ''}) =>
      items(kind: CatalogKind.frame, query: query);

  @override
  Future<List<CatalogItem>> lensOptions() => items(kind: CatalogKind.lens);

  @override
  Future<List<CatalogItem>> repairServices() =>
      items(kind: CatalogKind.repairService);
}

class MockOrdersRepository implements OrdersRepository {
  MockOrdersRepository() : _orders = seedOrders() {
    for (final Order order in _orders) {
      if (order.orderNo >= _nextOrderNo) {
        _nextOrderNo = order.orderNo + 1;
      }
    }
  }

  final List<Order> _orders;
  int _nextOrderNo = 1044;

  @override
  Future<List<Order>> listOrders({required Staff viewer}) async {
    await Future<void>.delayed(_latency);
    final List<Order> visible = _orders
        .where((Order order) =>
            viewer.isSupervisor || order.createdById == viewer.id)
        .toList(growable: false);
    visible.sort((Order a, Order b) => b.createdAt.compareTo(a.createdAt));
    return visible;
  }

  @override
  Future<int> nextOrderNo() async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    return _nextOrderNo;
  }

  @override
  Future<Order> getOrder(String orderId) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return _orders.firstWhere((Order order) => order.id == orderId);
  }

  @override
  Future<Order> createOrder(OrderDraft draft, {required Staff createdBy}) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final Order order = Order(
      id: 'order-${_nextOrderNo}',
      orderNo: _nextOrderNo,
      customerName: draft.customerName,
      customerPhone: draft.customerPhone,
      type: draft.type,
      status: OrderStatus.pending,
      lines: List<OrderLine>.unmodifiable(draft.lines),
      discount: draft.discount,
      paymentState: PaymentState.unpaid,
      amountPaid: 0,
      createdAt: DateTime.now(),
      createdById: createdBy.id,
      createdByName: createdBy.name,
      prescription: draft.prescription,
      repair: draft.repair,
      notes: draft.notes,
      promisedAt: draft.promisedAt,
    );
    _nextOrderNo++;
    _orders.insert(0, order);
    return order;
  }

  @override
  Future<Order> updateStatus(String orderId, OrderStatus status) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final int index = _orders.indexWhere((Order order) => order.id == orderId);
    if (index == -1) {
      throw StateError('الأوردر غير موجود');
    }
    final Order updated = _orders[index].copyWith(status: status);
    _orders[index] = updated;
    return updated;
  }

  @override
  Future<Order> recordPayment(
    String orderId, {
    required PaymentState state,
    required int amountPaid,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final int index = _orders.indexWhere((Order order) => order.id == orderId);
    if (index == -1) {
      throw StateError('الأوردر غير موجود');
    }
    final Order order = _orders[index];
    final int paid = amountPaid < 0 ? 0 : amountPaid;
    final PaymentState resolved = paid >= order.total
        ? PaymentState.paid
        : (paid > 0 ? PaymentState.partial : PaymentState.unpaid);
    final Order updated = order.copyWith(
      paymentState: resolved,
      amountPaid: paid,
    );
    _orders[index] = updated;
    return updated;
  }

  @override
  Future<SalesSummary> summaryForDay(DateTime day) async {
    await Future<void>.delayed(_latency);
    final List<Order> todays = _orders.where((Order order) {
      final DateTime created = order.createdAt;
      return created.year == day.year &&
          created.month == day.month &&
          created.day == day.day &&
          order.status != OrderStatus.cancelled;
    }).toList(growable: false);

    int revenue = 0;
    int collected = 0;
    int pending = 0;
    for (final Order order in todays) {
      revenue += order.total;
      collected += order.amountPaid;
      if (order.status == OrderStatus.pending ||
          order.status == OrderStatus.inProgress) {
        pending++;
      }
    }

    return SalesSummary(
      orderCount: todays.length,
      revenue: revenue,
      collected: collected,
      pendingCount: pending,
    );
  }
}
