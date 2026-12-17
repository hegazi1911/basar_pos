import '../../app/format.dart';
import '../calculations.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import 'mock_data.dart';
import 'mock_repositories.dart';

const Duration _latency = Duration(milliseconds: 220);

class MockExpensesRepository implements ExpensesRepository {
  MockExpensesRepository() : _expenses = seedExpenses();

  final List<Expense> _expenses;
  int _seq = 100;

  @override
  Future<List<Expense>> list({int limit = 50}) async {
    await Future<void>.delayed(_latency);
    final List<Expense> sorted = List<Expense>.of(_expenses)
      ..sort((Expense a, Expense b) => b.date.compareTo(a.date));
    return sorted.take(limit).toList(growable: false);
  }

  @override
  Future<Expense> add({
    required String description,
    required String category,
    required int amount,
    required Staff enteredBy,
  }) async {
    await Future<void>.delayed(_latency);
    _seq++;
    final Expense expense = Expense(
      id: 'exp-$_seq',
      description: description,
      category: category,
      amount: amount,
      date: DateTime.now(),
      enteredByName: enteredBy.name,
    );
    _expenses.add(expense);
    return expense;
  }

  @override
  Future<int> totalForDay(DateTime day) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return _expenses
        .where((Expense expense) => _sameDay(expense.date, day))
        .fold<int>(0, (int sum, Expense expense) => sum + expense.amount);
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class MockStaffRepository implements StaffRepository {
  MockStaffRepository() : _staff = List<Staff>.of(mockStaff);

  final List<Staff> _staff;
  int _seq = 100;

  @override
  Future<List<Staff>> list() async {
    await Future<void>.delayed(_latency);
    return List<Staff>.unmodifiable(_staff);
  }

  @override
  Future<Staff> add({
    required String name,
    required StaffRole role,
    required int salary,
    required String shift,
  }) async {
    await Future<void>.delayed(_latency);
    _seq++;
    final Staff staff = Staff(
      id: 'staff-$_seq',
      name: name,
      role: role,
      branchName: mockStaff.first.branchName,
      shift: shift,
      salary: salary,
    );
    _staff.add(staff);
    return staff;
  }
}

class MockShiftRepository implements ShiftRepository {
  MockShiftRepository({required MockOrdersRepository orders})
      : _orders = orders,
        _shifts = seedShifts();

  final MockOrdersRepository _orders;
  final List<Shift> _shifts;
  int _seq = 100;

  /// A shift's collected amount is not stored: it is the sum of the paid
  /// amounts of the orders created while the shift was open.
  Future<Shift> _withCollected(Shift shift) async {
    final List<Order> orders = await _orders.listOrders(viewer: mockStaff.first);
    final int collected = Figures.collectedInShift(
      orders: orders,
      openedAt: shift.openedAt,
      closedAt: shift.closedAt,
    );
    return Shift(
      id: shift.id,
      title: shift.title,
      openedAt: shift.openedAt,
      closedAt: shift.closedAt,
      openingCash: shift.openingCash,
      collectedCash: collected,
      isOpen: shift.isOpen,
      openedByName: shift.openedByName,
      sessionNo: shift.sessionNo,
    );
  }

  @override
  Future<Shift> currentShift() async {
    await Future<void>.delayed(_latency);
    final int index = _shifts.indexWhere((Shift shift) => shift.isOpen);
    if (index >= 0) {
      return _withCollected(_shifts[index]);
    }
    return _withCollected(_closedShift());
  }

  @override
  Future<List<Shift>> history({int limit = 10}) async {
    await Future<void>.delayed(_latency);
    final List<Shift> enriched = <Shift>[];
    for (final Shift shift in _shifts.take(limit)) {
      enriched.add(await _withCollected(shift));
    }
    return enriched;
  }

  @override
  Future<Shift> openShift({
    required int openingCash,
    required Staff openedBy,
  }) async {
    await Future<void>.delayed(_latency);
    _seq++;
    final DateTime openedAt = DateTime.now();
    final Shift shift = Shift(
      id: 'shift-$_seq',
      title: 'الوردية ${Clock.shiftName(openedAt)}',
      openedAt: openedAt,
      openingCash: openingCash,
      collectedCash: 0,
      isOpen: true,
      openedByName: openedBy.name,
      sessionNo: _shifts.length + 1,
    );
    _shifts.insert(0, shift);
    return _withCollected(shift);
  }

  @override
  Future<Shift> closeShift() async {
    await Future<void>.delayed(_latency);
    final int index = _shifts.indexWhere((Shift shift) => shift.isOpen);
    if (index < 0) {
      return _withCollected(_closedShift());
    }
    final Shift open = _shifts[index];
    final Shift closed = Shift(
      id: open.id,
      title: open.title,
      openedAt: open.openedAt,
      closedAt: DateTime.now(),
      openingCash: open.openingCash,
      collectedCash: open.collectedCash,
      isOpen: false,
      openedByName: open.openedByName,
      sessionNo: open.sessionNo,
    );
    _shifts[index] = closed;
    return _withCollected(closed);
  }

  static Shift _closedShift() => Shift(
        id: 'shift-closed',
        title: '',
        openedAt: DateTime.now(),
        openingCash: 0,
        collectedCash: 0,
        isOpen: false,
        openedByName: '',
        sessionNo: 0,
      );
}

class MockStockRepository implements StockRepository {
  MockStockRepository()
      : _batches = seedBatches(),
        _levels = List<StockLevel>.of(mockStockLevels);

  final List<StockBatch> _batches;
  final List<StockLevel> _levels;
  int _seq = 1043;

  @override
  Future<List<StockLevel>> levels() async {
    await Future<void>.delayed(_latency);
    return List<StockLevel>.unmodifiable(_levels);
  }

  @override
  Future<List<StockBatch>> batches({int limit = 10}) async {
    await Future<void>.delayed(_latency);
    return _batches.take(limit).toList(growable: false);
  }

  @override
  Future<StockBatch> addBatch({
    required String supplier,
    required String model,
    required String category,
    required int quantity,
    required int unitCost,
    required int discount,
  }) async {
    await Future<void>.delayed(_latency);
    _seq++;
    final int total = (quantity * unitCost) - discount;
    final StockBatch batch = StockBatch(
      id: 'batch-$_seq',
      batchNo: 'B-$_seq',
      supplier: supplier,
      model: model,
      category: category,
      itemCount: quantity,
      totalCost: total < 0 ? 0 : total,
      receivedAt: DateTime.now(),
    );
    _batches.insert(0, batch);

    final int index = _levels.indexWhere(
      (StockLevel level) => level.category == category,
    );
    if (index >= 0) {
      final StockLevel level = _levels[index];
      _levels[index] = StockLevel(
        category: level.category,
        quantity: level.quantity + quantity,
        capacity: level.capacity,
        lowThreshold: level.lowThreshold,
      );
    } else {
      _levels.add(
        StockLevel(
          category: category,
          quantity: quantity,
          capacity: quantity * 2,
          lowThreshold: 5,
        ),
      );
    }
    return batch;
  }
}

class MockPriceRepository implements PriceRepository {
  MockPriceRepository() : _prices = seedPrices();

  final List<PriceEntry> _prices;
  int _seq = 100;

  @override
  Future<List<PriceEntry>> list() async {
    await Future<void>.delayed(_latency);
    return List<PriceEntry>.unmodifiable(_prices);
  }

  @override
  Future<PriceEntry> add({
    required String classification,
    required String name,
    required int salePrice,
    String category = '',
  }) async {
    await Future<void>.delayed(_latency);
    _seq++;
    final PriceEntry entry = PriceEntry(
      id: 'price-$_seq',
      classification: classification,
      name: name,
      salePrice: salePrice,
      updatedAt: DateTime.now(),
      category: category,
    );
    _prices.insert(0, entry);
    return entry;
  }

  @override
  Future<PriceEntry> update({
    required String id,
    required String classification,
    required String name,
    required int salePrice,
    String category = '',
  }) async {
    await Future<void>.delayed(_latency);
    final int index = _prices.indexWhere((PriceEntry item) => item.id == id);
    if (index < 0) {
      throw StateError('البند مش موجود');
    }
    final PriceEntry entry = PriceEntry(
      id: id,
      classification: classification,
      category: category,
      name: name,
      salePrice: salePrice,
      updatedAt: DateTime.now(),
    );
    _prices[index] = entry;
    return entry;
  }

  @override
  Future<void> remove(String id) async {
    await Future<void>.delayed(_latency);
    final int index = _prices.indexWhere((PriceEntry item) => item.id == id);
    if (index < 0) {
      throw StateError('البند مش موجود');
    }
    _prices.removeAt(index);
  }
}

/// Builds the dashboard and report numbers from the orders and expenses the
/// other mock repositories hold, through the shared calculator in
/// lib/data/calculations.dart, so the figures always match the lists.
class MockReportsRepository implements ReportsRepository {
  MockReportsRepository({
    required MockOrdersRepository orders,
    required MockExpensesRepository expenses,
    required MockStaffRepository staff,
  })  : _orders = orders,
        _expenses = expenses,
        _staff = staff;

  final MockOrdersRepository _orders;
  final MockExpensesRepository _expenses;
  final MockStaffRepository _staff;

  @override
  Future<List<TransactionEntry>> recentTransactions({int limit = 8}) async {
    final List<Order> orders = await _orders.listOrders(viewer: mockStaff.first);
    final List<Expense> expenses = await _expenses.list(limit: 50);

    final List<TransactionEntry> entries = <TransactionEntry>[
      for (final Order order in orders)
        if (order.amountPaid > 0)
          TransactionEntry(
            id: order.id,
            title: order.customerName,
            subtitle: 'أوردر #${order.orderNo}',
            amount: order.amountPaid,
            at: order.createdAt,
          ),
      for (final Expense expense in expenses)
        TransactionEntry(
          id: expense.id,
          title: expense.description,
          subtitle: expense.category,
          amount: -expense.amount,
          at: expense.date,
        ),
    ];

    entries.sort((TransactionEntry a, TransactionEntry b) =>
        b.at.compareTo(a.at));
    return entries.take(limit).toList(growable: false);
  }

  @override
  Future<DailyReport> dailyReport(DateTime day) async {
    final List<Order> orders = await _orders.listOrders(viewer: mockStaff.first);
    final List<Expense> expenses = await _expenses.list(limit: 200);

    final DayFigures figures = Figures.forDay(
      orders: orders,
      expenses: expenses,
      day: day,
    );
    final DayFigures previous = Figures.forDay(
      orders: orders,
      expenses: expenses,
      day: day.subtract(const Duration(days: 1)),
    );

    final List<TransactionEntry> entries = <TransactionEntry>[
      for (final Order order in orders)
        if (_sameDay(order.createdAt, day) && order.amountPaid > 0)
          TransactionEntry(
            id: order.id,
            title: order.customerName,
            subtitle: 'أوردر #${order.orderNo}',
            amount: order.amountPaid,
            at: order.createdAt,
          ),
      for (final Expense expense in expenses)
        if (_sameDay(expense.date, day))
          TransactionEntry(
            id: expense.id,
            title: expense.description,
            subtitle: expense.category,
            amount: -expense.amount,
            at: expense.date,
          ),
    ]..sort((TransactionEntry a, TransactionEntry b) =>
        b.at.compareTo(a.at));

    return DailyReport(
      day: day,
      figures: figures,
      entries: entries,
      salesCaption: Labels.longDate(day),
      expensesCaption:
          Figures.comparedToYesterday(figures.expenses, previous.expenses),
    );
  }

  @override
  Future<MonthlySummary> monthlySummary(DateTime month) async {
    final List<Order> orders = await _orders.listOrders(viewer: mockStaff.first);
    final List<Expense> expenses = await _expenses.list(limit: 200);

    final List<Order> monthOrders = orders
        .where((Order order) =>
            order.createdAt.year == month.year &&
            order.createdAt.month == month.month)
        .toList(growable: false);
    final int revenue = monthOrders.fold<int>(
      0,
      (int sum, Order order) => sum + order.total,
    );
    final int expenseTotal = expenses
        .where((Expense expense) =>
            expense.date.year == month.year &&
            expense.date.month == month.month)
        .fold<int>(0, (int sum, Expense expense) => sum + expense.amount);

    final List<Staff> staff = await _staff.list();
    final int salaries = staff
        .where((Staff member) => member.isActive)
        .fold<int>(0, (int sum, Staff member) => sum + member.salary);

    return MonthlySummary(
      revenue: revenue,
      expenses: expenseTotal,
      salaries: salaries,
      orderCount: monthOrders.length,
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
