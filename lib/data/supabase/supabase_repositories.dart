import 'package:supabase_flutter/supabase_flutter.dart';

import '../calculations.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import 'row_mapping.dart';

const String _orderSelect = 'id, order_no, customer_name, customer_phone, '
    'type, status, notes, subtotal, discount, total, payment_state, '
    'amount_paid, created_at, created_by, promised_at, staff(name), '
    'items:order_items(id, description, quantity, unit_price, stock_item_id, '
    'lens_type, lens_index, coating, tint), '
    'prescription:lens_prescriptions(eye, sph, cyl, axis, add_power, pd), '
    'repair:repairs(glasses_type, fault, delivery_date, notes)';

DateTime _startOfDay(DateTime day) =>
    DateTime(day.year, day.month, day.day);

DateTime _startOfNextDay(DateTime day) =>
    DateTime(day.year, day.month, day.day).add(const Duration(days: 1));

DateTime _startOfMonth(DateTime month) => DateTime(month.year, month.month);

DateTime _startOfNextMonth(DateTime month) =>
    DateTime(month.year, month.month + 1);

class SupabaseCatalogRepository implements CatalogRepository {
  SupabaseCatalogRepository(this._db);

  final SupabaseClient _db;

  Future<List<CatalogItem>> _items({String? kind, String query = ''}) async {
    dynamic builder = _db
        .from('stock_items')
        .select('id, code, name, kind, category, quantity, sale_price, '
            'frame:frames(brand, color, model)')
        .eq('is_active', true);
    if (kind != null) {
      builder = builder.eq('kind', kind);
    }
    final String term = query.trim();
    if (term.isNotEmpty) {
      builder = builder.ilike('name', '%$term%');
    }
    final List<dynamic> rows = await builder.order('name') as List<dynamic>;
    return rows.map(catalogItemFromRow).toList();
  }

  @override
  Future<List<CatalogItem>> items({CatalogKind? kind, String query = ''}) =>
      _items(kind: kind == null ? null : dbKind(kind), query: query);

  @override
  Future<List<CatalogItem>> frames({String query = ''}) =>
      _items(kind: 'frame', query: query);

  @override
  Future<List<CatalogItem>> lensOptions() => _items(kind: 'lens');

  @override
  Future<List<CatalogItem>> repairServices() => _items(kind: 'other');
}

class SupabaseOrdersRepository implements OrdersRepository {
  SupabaseOrdersRepository(this._db);

  final SupabaseClient _db;

  @override
  Future<List<Order>> listOrders({required Staff viewer}) async {
    dynamic builder = _db
        .from('orders')
        .select(_orderSelect);
    if (!viewer.isSupervisor) {
      builder = builder.eq('created_by', viewer.id);
    }
    final List<dynamic> rows =
        await builder.order('created_at', ascending: false).limit(200)
            as List<dynamic>;
    return rows.map(orderFromRow).toList();
  }

  @override
  Future<Order> getOrder(String orderId) async {
    final dynamic row = await _db
        .from('orders')
        .select(_orderSelect)
        .eq('id', orderId)
        .single();
    return orderFromRow(row);
  }

  @override
  Future<int> nextOrderNo() async {
    final dynamic row = await _db
        .from('orders')
        .select('order_no')
        .order('order_no', ascending: false)
        .limit(1)
        .maybeSingle();
    if (row == null) {
      return 1;
    }
    return (int.tryParse('${row['order_no']}') ?? 0) + 1;
  }

  @override
  Future<Order> createOrder(OrderDraft draft, {required Staff createdBy}) async {
    final dynamic created = await _db
        .from('orders')
        .insert(<String, dynamic>{
          'customer_name': draft.customerName,
          'customer_phone': draft.customerPhone,
          'type': dbType(draft.type),
          'notes': draft.notes,
          'status': 'pending',
          'subtotal': pounds(draft.subtotal),
          'discount': pounds(draft.discount),
          'total': pounds(draft.total),
          'payment_state': 'unpaid',
          'amount_paid': 0,
          'created_by': createdBy.id,
          'promised_at':
              draft.promisedAt?.toIso8601String().split('T').first,
        })
        .select('id')
        .single();
    final String orderId = '${created['id']}';

    if (draft.lines.isNotEmpty) {
      await _db.from('order_items').insert(<Map<String, dynamic>>[
        for (final OrderLine line in draft.lines)
          <String, dynamic>{
            'order_id': orderId,
            'kind': draft.type == OrderType.frames
                ? 'frame'
                : (draft.type == OrderType.repair ? 'service' : 'lens'),
            'stock_item_id': line.catalogItemId,
            'description': line.description,
            'quantity': line.quantity,
            'unit_price': pounds(line.unitPrice),
            'lens_type': line.lensType.isEmpty ? null : line.lensType,
            'lens_index': line.lensIndex.isEmpty ? null : line.lensIndex,
            'coating': line.coating.isEmpty ? null : line.coating,
            'tint': line.tint.isEmpty ? null : line.tint,
          },
      ]);
    }

    // كل بند مربوط بصنف مخزون بينزل حركة صرف، والمخزون بيتحدّث بالحركة نفسها
    // (trigger في 003_order_workflow.sql)، عشان المرتجع بعدين يبقى ممكن.
    final List<Map<String, dynamic>> movements = <Map<String, dynamic>>[
      for (final OrderLine line in draft.lines)
        if (line.catalogItemId != null)
          <String, dynamic>{
            'stock_item_id': line.catalogItemId,
            'delta': -line.quantity,
            'reason': 'sale',
            'order_id': orderId,
            'created_by': createdBy.id,
          },
    ];
    if (movements.isNotEmpty) {
      await _db.from('stock_movements').insert(movements);
    }

    final Prescription? prescription = draft.prescription;
    if (prescription != null && !prescription.isEmpty) {
      final List<Map<String, dynamic>> rows = <Map<String, dynamic>>[];
      if (!prescription.right.isEmpty) {
        rows.add(<String, dynamic>{
          'order_id': orderId,
          'eye': 'right',
          'sph': prescription.right.sph,
          'cyl': prescription.right.cyl,
          'axis': prescription.right.axis,
          'add_power': prescription.right.add,
          'pd': prescription.right.pd,
        });
      }
      if (!prescription.left.isEmpty) {
        rows.add(<String, dynamic>{
          'order_id': orderId,
          'eye': 'left',
          'sph': prescription.left.sph,
          'cyl': prescription.left.cyl,
          'axis': prescription.left.axis,
          'add_power': prescription.left.add,
          'pd': prescription.left.pd,
        });
      }
      if (rows.isNotEmpty) {
        await _db.from('lens_prescriptions').insert(rows);
      }
    }

    final RepairDetails? repair = draft.repair;
    if (repair != null) {
      await _db.from('repairs').insert(<String, dynamic>{
        'order_id': orderId,
        'glasses_type': repair.glassesType,
        'fault': repair.fault,
        'delivery_date': repair.deliveryDate?.toIso8601String().split('T').first,
        'notes': repair.notes,
      });
    }

    return getOrder(orderId);
  }

  @override
  Future<Order> updateStatus(String orderId, OrderStatus status) async {
    await _db
        .from('orders')
        .update(<String, dynamic>{'status': dbStatus(status)}).eq('id', orderId);
    return getOrder(orderId);
  }

  @override
  Future<Order> recordPayment(
    String orderId, {
    required PaymentState state,
    required int amountPaid,
  }) async {
    await _db.from('orders').update(<String, dynamic>{
      'payment_state': dbPayment(state),
      'amount_paid': pounds(amountPaid),
    }).eq('id', orderId);
    return getOrder(orderId);
  }

  Future<List<Order>> _ordersBetween(DateTime from, DateTime to) async {
    final List<dynamic> rows = await _db
        .from('orders')
        .select(_orderSelect)
        .gte('created_at', from.toUtc().toIso8601String())
        .lt('created_at', to.toUtc().toIso8601String())
        .order('created_at', ascending: false) as List<dynamic>;
    return rows.map(orderFromRow).toList();
  }

  @override
  Future<SalesSummary> summaryForDay(DateTime day) async {
    final List<Order> orders =
        await _ordersBetween(_startOfDay(day), _startOfNextDay(day));
    int revenue = 0;
    int collected = 0;
    int pending = 0;
    for (final Order order in orders) {
      revenue += order.total;
      collected += order.amountPaid;
      if (order.paymentState != PaymentState.paid) {
        pending++;
      }
    }
    return SalesSummary(
      orderCount: orders.length,
      revenue: revenue,
      collected: collected,
      pendingCount: pending,
    );
  }
}

class SupabaseExpensesRepository implements ExpensesRepository {
  SupabaseExpensesRepository(this._db);

  final SupabaseClient _db;

  static const String _select =
      'id, description, category, amount, expense_date, entered_by, staff(name)';

  @override
  Future<List<Expense>> list({int limit = 50}) async {
    final List<dynamic> rows = await _db
        .from('expenses')
        .select(_select)
        .order('expense_date', ascending: false)
        .limit(limit) as List<dynamic>;
    return rows.map(expenseFromRow).toList();
  }

  @override
  Future<Expense> add({
    required String description,
    required String category,
    required int amount,
    required Staff enteredBy,
  }) async {
    final dynamic row = await _db
        .from('expenses')
        .insert(<String, dynamic>{
          'description': description,
          'category': category,
          'amount': pounds(amount),
          'expense_date': DateTime.now().toIso8601String().split('T').first,
          'entered_by': enteredBy.id,
        })
        .select(_select)
        .single();
    return expenseFromRow(row);
  }

  Future<List<Expense>> between(DateTime from, DateTime to) async {
    final List<dynamic> rows = await _db
        .from('expenses')
        .select(_select)
        .gte('expense_date', from.toIso8601String().split('T').first)
        .lt('expense_date', to.toIso8601String().split('T').first)
        .order('expense_date', ascending: false) as List<dynamic>;
    return rows.map(expenseFromRow).toList();
  }

  @override
  Future<int> totalForDay(DateTime day) async {
    final List<Expense> rows =
        await between(_startOfDay(day), _startOfNextDay(day));
    return rows.fold<int>(0, (int sum, Expense item) => sum + item.amount);
  }
}

class SupabaseStaffRepository implements StaffRepository {
  SupabaseStaffRepository(this._db);

  final SupabaseClient _db;

  @override
  Future<List<Staff>> list() async {
    final List<dynamic> rows = await _db
        .from('staff')
        .select('id, name, role, shift, salary, status, branch:branches(name)')
        .order('created_at') as List<dynamic>;
    return rows.map(staffFromRow).toList();
  }

  @override
  Future<Staff> add({
    required String name,
    required StaffRole role,
    required int salary,
    required String shift,
  }) async {
    // A staff row's id is an auth user, and creating auth users needs the
    // service role key, which the app never holds. Ahmed adds people from the
    // Supabase dashboard (or the seed file), then the row shows up here.
    throw StateError(
      'إضافة موظف تتم من لوحة Supabase، لأن كل موظف حساب دخول',
    );
  }
}

class SupabaseShiftRepository implements ShiftRepository {
  SupabaseShiftRepository(this._db, this._orders);

  final SupabaseClient _db;
  final SupabaseOrdersRepository _orders;

  static const String _select = 'id, employee_id, start_time, end_time, '
      'starting_cash, closing_balance, staff(name)';

  Shift _shiftFromRow(dynamic row, int index, List<dynamic> all) {
    final Map<String, dynamic> map = Map<String, dynamic>.from(row as Map);
    final DateTime openedAt = DateTime.parse('${map['start_time']}').toLocal();
    final DateTime? closedAt = map['end_time'] == null
        ? null
        : DateTime.parse('${map['end_time']}').toLocal();
    final dynamic staffRow = map['staff'];
    final String name = staffRow is Map ? '${staffRow['name']}' : '';
    final int openingCash = money(map['starting_cash']);
    return Shift(
      id: '${map['id']}',
      openedAt: openedAt,
      closedAt: closedAt,
      openingCash: openingCash,
      collectedCash: 0,
      isOpen: closedAt == null,
      openedByName: name,
      title: openedAt.hour < 12 ? 'الوردية الصباحية' : 'الوردية المسائية',
      sessionNo: all.length - index,
    );
  }

  Future<Shift> _withCollected(Shift shift) async {
    final List<Order> orders =
        await _orders._ordersBetween(shift.openedAt, shift.closedAt ?? DateTime.now());
    final int collected = Figures.collectedInShift(
      orders: orders,
      openedAt: shift.openedAt,
      closedAt: shift.closedAt,
    );
    return Shift(
      id: shift.id,
      openedAt: shift.openedAt,
      closedAt: shift.closedAt,
      openingCash: shift.openingCash,
      collectedCash: collected,
      isOpen: shift.isOpen,
      openedByName: shift.openedByName,
      title: shift.title,
      sessionNo: shift.sessionNo,
    );
  }

  @override
  Future<Shift> currentShift() async {
    final dynamic row = await _db
        .from('shifts')
        .select(_select)
        .isFilter('end_time', null)
        .order('start_time', ascending: false)
        .limit(1)
        .maybeSingle();
    if (row == null) {
      throw StateError('مفيش وردية مفتوحة');
    }
    return _withCollected(_shiftFromRow(row, 0, <dynamic>[row]));
  }

  @override
  Future<List<Shift>> history({int limit = 10}) async {
    final List<dynamic> rows = await _db
        .from('shifts')
        .select(_select)
        .order('start_time', ascending: false)
        .limit(limit) as List<dynamic>;
    final List<Shift> shifts = <Shift>[];
    for (int i = 0; i < rows.length; i++) {
      shifts.add(await _withCollected(_shiftFromRow(rows[i], i, rows)));
    }
    return shifts;
  }

  @override
  Future<Shift> openShift({
    required int openingCash,
    required Staff openedBy,
  }) async {
    final dynamic row = await _db
        .from('shifts')
        .insert(<String, dynamic>{
          'employee_id': openedBy.id,
          'starting_cash': pounds(openingCash),
        })
        .select(_select)
        .single();
    return _shiftFromRow(row, 0, <dynamic>[row]);
  }

  @override
  Future<Shift> closeShift() async {
    final Shift open = await currentShift();
    final dynamic row = await _db
        .from('shifts')
        .update(<String, dynamic>{
          'end_time': DateTime.now().toUtc().toIso8601String(),
          'closing_balance': pounds(open.openingCash + open.collectedCash),
        })
        .eq('id', open.id)
        .select(_select)
        .single();
    return _withCollected(_shiftFromRow(row, 0, <dynamic>[row]));
  }
}

class SupabaseStockRepository implements StockRepository {
  SupabaseStockRepository(this._db);

  final SupabaseClient _db;

  @override
  Future<List<StockLevel>> levels() async {
    final List<dynamic> rows = await _db
        .from('stock_items')
        .select('category, quantity, reorder_level, kind')
        .eq('is_active', true) as List<dynamic>;
    final Map<String, List<Map<String, dynamic>>> byCategory =
        <String, List<Map<String, dynamic>>>{};
    for (final dynamic raw in rows) {
      final Map<String, dynamic> map = Map<String, dynamic>.from(raw as Map);
      final String category = '${map['category'] ?? map['kind'] ?? 'أخرى'}';
      byCategory.putIfAbsent(category, () => <Map<String, dynamic>>[]).add(map);
    }
    final List<StockLevel> levels = <StockLevel>[];
    byCategory.forEach((String category, List<Map<String, dynamic>> items) {
      int quantity = 0;
      int reorder = 0;
      for (final Map<String, dynamic> item in items) {
        quantity += (item['quantity'] as num?)?.toInt() ?? 0;
        reorder += (item['reorder_level'] as num?)?.toInt() ?? 0;
      }
      final int capacity = reorder * 3 > quantity ? reorder * 3 : quantity + 1;
      levels.add(StockLevel(
        category: category,
        quantity: quantity,
        capacity: capacity,
        lowThreshold: reorder,
      ));
    });
    levels.sort((StockLevel a, StockLevel b) => b.quantity.compareTo(a.quantity));
    return levels;
  }

  @override
  Future<List<StockBatch>> batches({int limit = 10}) async {
    final List<dynamic> rows = await _db
        .from('stock_batches')
        .select('id, batch_code, quantity_received, unit_cost, supplier, '
            'received_at, stock_items(name, category)')
        .order('received_at', ascending: false)
        .limit(limit) as List<dynamic>;
    return rows.map((dynamic raw) {
      final Map<String, dynamic> map = Map<String, dynamic>.from(raw as Map);
      final dynamic item = map['stock_items'];
      final Map<String, dynamic> itemMap =
          item is Map ? Map<String, dynamic>.from(item) : <String, dynamic>{};
      final int quantity = (map['quantity_received'] as num?)?.toInt() ?? 0;
      return StockBatch(
        id: '${map['id']}',
        batchNo: '${map['batch_code'] ?? ''}',
        supplier: '${map['supplier'] ?? ''}',
        model: '${itemMap['name'] ?? ''}',
        category: '${itemMap['category'] ?? ''}',
        itemCount: quantity,
        totalCost: money(map['unit_cost']) * quantity,
        receivedAt: DateTime.parse('${map['received_at']}').toLocal(),
      );
    }).toList();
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
    final dynamic existing = await _db
        .from('stock_items')
        .select('id, quantity')
        .eq('name', model)
        .limit(1)
        .maybeSingle();
    String stockItemId;
    int currentQuantity = 0;
    if (existing == null) {
      final dynamic created = await _db
          .from('stock_items')
          .insert(<String, dynamic>{
            'code': 'SB-${DateTime.now().millisecondsSinceEpoch}',
            'name': model,
            'kind': 'frame',
            'category': category,
            'quantity': quantity,
            'unit_cost': pounds(unitCost),
            'sale_price': pounds(unitCost * 2),
            'reorder_level': 5,
          })
          .select('id')
          .single();
      stockItemId = '${created['id']}';
      return _batchResult(
        stockItemId: stockItemId,
        supplier: supplier,
        model: model,
        category: category,
        quantity: quantity,
        unitCost: unitCost,
        discount: discount,
      );
    }
    stockItemId = '${existing['id']}';
    currentQuantity = (existing['quantity'] as num?)?.toInt() ?? 0;
    return _batchResult(
      stockItemId: stockItemId,
      supplier: supplier,
      model: model,
      category: category,
      quantity: quantity,
      unitCost: unitCost,
      discount: discount,
      currentQuantity: currentQuantity,
    );
  }

  Future<StockBatch> _batchResult({
    required String stockItemId,
    required String supplier,
    required String model,
    required String category,
    required int quantity,
    required int unitCost,
    required int discount,
    int currentQuantity = 0,
  }) async {
    final int total = quantity * unitCost - discount;
    final int perUnit = quantity == 0 ? 0 : (total / quantity).round();
    final dynamic row = await _db
        .from('stock_batches')
        .insert(<String, dynamic>{
          'stock_item_id': stockItemId,
          'batch_code': 'B-${DateTime.now().millisecondsSinceEpoch}',
          'quantity_received': quantity,
          'quantity_remaining': quantity,
          'unit_cost': pounds(perUnit),
          'supplier': supplier,
          'received_at': DateTime.now().toIso8601String().split('T').first,
        })
        .select('id')
        .single();
    await _db
        .from('stock_items')
        .update(<String, dynamic>{'quantity': currentQuantity + quantity})
        .eq('id', stockItemId);
    return StockBatch(
      id: '${row['id']}',
      batchNo: 'B-${DateTime.now().millisecondsSinceEpoch}',
      supplier: supplier,
      model: model,
      category: category,
      itemCount: quantity,
      totalCost: total,
      receivedAt: DateTime.now(),
    );
  }
}

class SupabasePriceRepository implements PriceRepository {
  SupabasePriceRepository(this._db);

  final SupabaseClient _db;

  static const Map<String, String> _kindByClassification =
      <String, String>{
    'عدسات': 'lens',
    'إطارات': 'frame',
    'خدمات': 'other',
    'إكسسوارات': 'accessory',
  };

  static const Map<String, String> _classificationByKind = <String, String>{
    'lens': 'عدسات',
    'frame': 'إطارات',
    'other': 'خدمات',
    'accessory': 'إكسسوارات',
  };

  @override
  Future<List<PriceEntry>> list() async {
    final List<dynamic> rows = await _db
        .from('stock_items')
        .select('id, name, kind, category, sale_price, updated_at')
        .eq('is_active', true)
        .order('updated_at', ascending: false) as List<dynamic>;
    return rows.map((dynamic raw) {
      final Map<String, dynamic> map = Map<String, dynamic>.from(raw as Map);
      return PriceEntry(
        id: '${map['id']}',
        classification:
            _classificationByKind['${map['kind']}'] ?? 'إكسسوارات',
        category: '${map['category'] ?? ''}',
        name: '${map['name']}',
        salePrice: money(map['sale_price']),
        updatedAt: DateTime.parse('${map['updated_at']}').toLocal(),
      );
    }).toList();
  }

  @override
  Future<PriceEntry> add({
    required String classification,
    required String name,
    required int salePrice,
    String category = '',
  }) async {
    final String kind = _kindByClassification[classification] ?? 'accessory';
    final dynamic row = await _db
        .from('stock_items')
        .insert(<String, dynamic>{
          'code': 'PR-${DateTime.now().millisecondsSinceEpoch}',
          'name': name,
          'kind': kind,
          'category': category,
          'quantity': 0,
          'unit_cost': 0,
          'sale_price': pounds(salePrice),
        })
        .select('id, name, kind, category, sale_price, updated_at')
        .single();
    final Map<String, dynamic> map = Map<String, dynamic>.from(row as Map);
    await _db.from('price_records').insert(<String, dynamic>{
      'stock_item_id': map['id'],
      'sale_price': pounds(salePrice),
      'note': 'سعر افتتاحي',
    });
    return PriceEntry(
      id: '${map['id']}',
      classification: classification,
      category: category,
      name: name,
      salePrice: salePrice,
      updatedAt: DateTime.parse('${map['updated_at']}').toLocal(),
    );
  }

  @override
  Future<PriceEntry> update({
    required String id,
    required String classification,
    required String name,
    required int salePrice,
    String category = '',
  }) async {
    final String kind = _kindByClassification[classification] ?? 'accessory';
    final dynamic row = await _db
        .from('stock_items')
        .update(<String, dynamic>{
          'name': name,
          'kind': kind,
          'category': category,
          'sale_price': pounds(salePrice),
        })
        .eq('id', id)
        .select('id, name, kind, category, sale_price, updated_at')
        .single();
    // السعر القديم بيفضل في السجل، عشان أي بيعة قديمة تفضل مفهومة.
    await _db.from('price_records').insert(<String, dynamic>{
      'stock_item_id': id,
      'sale_price': pounds(salePrice),
      'note': 'تعديل سعر',
    });
    final Map<String, dynamic> map = Map<String, dynamic>.from(row as Map);
    return PriceEntry(
      id: '${map['id']}',
      classification: classification,
      category: category,
      name: name,
      salePrice: salePrice,
      updatedAt: DateTime.parse('${map['updated_at']}').toLocal(),
    );
  }

  @override
  Future<void> remove(String id) async {
    // البند اللي اتباع أو اتستلم قبل كده مبيتمسحش: الأوردر بيحتفظ بالسعر في
    // سطره، لكن الصنف نفسه بيفضل موجود عشان المخزون والتقارير.
    final List<dynamic> sold = await _db
        .from('order_items')
        .select('id')
        .eq('stock_item_id', id)
        .limit(1) as List<dynamic>;
    if (sold.isNotEmpty) {
      throw StateError('البند ده اتباع في أوردر، مش هينفع يتمسح. غيّر سعره بدل كده');
    }
    final List<dynamic> moved = await _db
        .from('stock_movements')
        .select('id')
        .eq('stock_item_id', id)
        .limit(1) as List<dynamic>;
    if (moved.isNotEmpty) {
      throw StateError('على البند ده حركة مخزون، مش هينفع يتمسح');
    }
    final List<dynamic> received = await _db
        .from('stock_batches')
        .select('id')
        .eq('stock_item_id', id)
        .limit(1) as List<dynamic>;
    if (received.isNotEmpty) {
      throw StateError('البند ده جه في دفعة مخزون، مش هينفع يتمسح');
    }
    await _db.from('stock_items').delete().eq('id', id);
  }
}

class SupabaseReportsRepository implements ReportsRepository {
  SupabaseReportsRepository(this._orders, this._expenses, this._staff);

  final SupabaseOrdersRepository _orders;
  final SupabaseExpensesRepository _expenses;
  final SupabaseStaffRepository _staff;

  List<TransactionEntry> _entries(List<Order> orders, List<Expense> expenses) {
    final List<TransactionEntry> entries = <TransactionEntry>[
      for (final Order order in orders)
        if (order.amountPaid > 0)
          TransactionEntry(
            id: 'order-${order.id}',
            title: 'طلب #${order.orderNo}',
            subtitle: order.customerName,
            amount: order.amountPaid,
            at: order.createdAt,
          ),
      for (final Expense expense in expenses)
        TransactionEntry(
          id: 'expense-${expense.id}',
          title: expense.description,
          subtitle: expense.category,
          amount: -expense.amount,
          at: expense.date,
        ),
    ];
    entries.sort((TransactionEntry a, TransactionEntry b) => b.at.compareTo(a.at));
    return entries;
  }

  @override
  Future<List<TransactionEntry>> recentTransactions({int limit = 8}) async {
    final List<Order> orders = await _orders._ordersBetween(
      DateTime.now().subtract(const Duration(days: 7)),
      DateTime.now().add(const Duration(days: 1)),
    );
    final List<Expense> expenses = await _expenses.between(
      DateTime.now().subtract(const Duration(days: 7)),
      DateTime.now().add(const Duration(days: 1)),
    );
    final List<TransactionEntry> entries = _entries(orders, expenses);
    return entries.take(limit).toList();
  }

  @override
  Future<DailyReport> dailyReport(DateTime day) async {
    final List<Order> orders =
        await _orders._ordersBetween(_startOfDay(day), _startOfNextDay(day));
    final List<Expense> expenses =
        await _expenses.between(_startOfDay(day), _startOfNextDay(day));
    final List<Order> yesterday = await _orders._ordersBetween(
      _startOfDay(day).subtract(const Duration(days: 1)),
      _startOfDay(day),
    );
    final DayFigures figures =
        Figures.forDay(orders: orders, expenses: expenses, day: day);
    final int yesterdaySales =
        yesterday.fold<int>(0, (int sum, Order item) => sum + item.total);
    return DailyReport(
      day: day,
      figures: figures,
      entries: _entries(orders, expenses),
      salesCaption: Figures.comparedToYesterday(figures.sales, yesterdaySales),
      expensesCaption: expenses.isEmpty ? 'مفيش مصاريف' : '${expenses.length} مصروف',
    );
  }

  @override
  Future<MonthlySummary> monthlySummary(DateTime month) async {
    final List<Order> orders =
        await _orders._ordersBetween(_startOfMonth(month), _startOfNextMonth(month));
    final List<Expense> expenses =
        await _expenses.between(_startOfMonth(month), _startOfNextMonth(month));
    final List<Staff> staff = await _staff.list();
    return MonthlySummary(
      revenue: orders.fold<int>(0, (int sum, Order item) => sum + item.total),
      expenses: expenses.fold<int>(0, (int sum, Expense item) => sum + item.amount),
      salaries: staff.fold<int>(0, (int sum, Staff item) => sum + item.salary),
      orderCount: orders.length,
    );
  }
}
