import '../models/models.dart';

/// Rows come back with numeric columns as num or String depending on the
/// driver, so every money value is read through here. The database stores
/// pounds with two decimals; the app works in integer piastres.
int money(Object? value) {
  if (value == null) {
    return 0;
  }
  if (value is int) {
    return value * 100;
  }
  if (value is num) {
    return (value * 100).round();
  }
  final double? parsed = double.tryParse('$value');
  return parsed == null ? 0 : (parsed * 100).round();
}

/// Piastres to the pounds value a numeric column takes.
num pounds(int piastres) => piastres / 100;

double? _double(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse('$value');
}

int? _int(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  return int.tryParse('$value');
}

DateTime _date(Object? value) =>
    DateTime.tryParse('$value')?.toLocal() ?? DateTime.now();

String _text(Object? value) => value == null ? '' : '$value';

Staff staffFromRow(dynamic row) {
  final Map<String, dynamic> map = Map<String, dynamic>.from(row as Map);
  final dynamic branch = map['branch'];
  final bool supervisor = _text(map['role']) == 'supervisor';
  return Staff(
    id: _text(map['id']),
    name: _text(map['name']),
    role: supervisor ? StaffRole.supervisor : StaffRole.employee,
    branchName: branch is Map ? _text(branch['name']) : '',
    shift: _text(map['shift']),
    salary: money(map['salary']),
    isActive: _text(map['status']) != 'inactive',
    jobTitle: supervisor ? 'مدير الفرع' : 'موظف مبيعات',
  );
}

const Map<String, CatalogKind> _kindByDb = <String, CatalogKind>{
  'frame': CatalogKind.frame,
  'lens': CatalogKind.lens,
  'accessory': CatalogKind.accessory,
  'other': CatalogKind.repairService,
};

const Map<CatalogKind, String> _dbByKind = <CatalogKind, String>{
  CatalogKind.frame: 'frame',
  CatalogKind.lens: 'lens',
  CatalogKind.accessory: 'accessory',
  CatalogKind.repairService: 'other',
};

String dbKind(CatalogKind kind) => _dbByKind[kind] ?? 'other';

CatalogItem catalogItemFromRow(dynamic row) {
  final Map<String, dynamic> map = Map<String, dynamic>.from(row as Map);
  final dynamic frame = map['frame'];
  final Map<String, dynamic> frameMap =
      frame is Map ? Map<String, dynamic>.from(frame) : <String, dynamic>{};
  final String brand = _text(frameMap['brand']);
  final String color = _text(frameMap['color']);
  final String model = _text(frameMap['model']);
  final String name = _text(map['name']);
  return CatalogItem(
    id: _text(map['id']),
    code: _text(map['code']),
    name: name.isEmpty && model.isNotEmpty ? model : name,
    kind: _kindByDb[_text(map['kind'])] ?? CatalogKind.accessory,
    salePrice: money(map['sale_price']),
    category: _text(map['category']),
    brand: brand,
    color: color,
    quantity: _int(map['quantity']) ?? 0,
  );
}

const Map<String, OrderType> _typeByDb = <String, OrderType>{
  'prescription': OrderType.prescription,
  'frames': OrderType.frames,
  'repair': OrderType.repair,
};

const Map<OrderType, String> _dbByType = <OrderType, String>{
  OrderType.prescription: 'prescription',
  OrderType.frames: 'frames',
  OrderType.repair: 'repair',
};

String dbType(OrderType type) => _dbByType[type] ?? 'prescription';

const Map<String, OrderStatus> _statusByDb = <String, OrderStatus>{
  'pending': OrderStatus.pending,
  'in_progress': OrderStatus.inProgress,
  'lab_ordered': OrderStatus.labOrdered,
  'lab_received': OrderStatus.labReceived,
  'ready': OrderStatus.ready,
  'delivered': OrderStatus.delivered,
  'cancelled': OrderStatus.cancelled,
};

const Map<OrderStatus, String> _dbByStatus = <OrderStatus, String>{
  OrderStatus.pending: 'pending',
  OrderStatus.inProgress: 'in_progress',
  OrderStatus.labOrdered: 'lab_ordered',
  OrderStatus.labReceived: 'lab_received',
  OrderStatus.ready: 'ready',
  OrderStatus.delivered: 'delivered',
  OrderStatus.cancelled: 'cancelled',
};

String dbStatus(OrderStatus status) => _dbByStatus[status] ?? 'pending';

const Map<String, PaymentState> _paymentByDb = <String, PaymentState>{
  'unpaid': PaymentState.unpaid,
  'partial': PaymentState.partial,
  'paid': PaymentState.paid,
  'refunded': PaymentState.unpaid,
};

const Map<PaymentState, String> _dbByPayment = <PaymentState, String>{
  PaymentState.unpaid: 'unpaid',
  PaymentState.partial: 'partial',
  PaymentState.paid: 'paid',
};

String dbPayment(PaymentState state) => _dbByPayment[state] ?? 'unpaid';

Order orderFromRow(dynamic row) {
  final Map<String, dynamic> map = Map<String, dynamic>.from(row as Map);
  final List<dynamic> itemRows =
      (map['items'] as List<dynamic>?) ?? const <dynamic>[];
  final List<OrderLine> lines = itemRows.map((dynamic item) {
    final Map<String, dynamic> line = Map<String, dynamic>.from(item as Map);
    return OrderLine(
      id: _text(line['id']),
      description: _text(line['description']),
      quantity: _int(line['quantity']) ?? 1,
      unitPrice: money(line['unit_price']),
      catalogItemId: line['stock_item_id'] as String?,
      lensType: _text(line['lens_type']),
      lensIndex: _text(line['lens_index']),
      coating: _text(line['coating']),
      tint: _text(line['tint']),
    );
  }).toList();

  final List<dynamic> prescriptionRows =
      (map['prescription'] as List<dynamic>?) ?? const <dynamic>[];
  EyePrescription? right;
  EyePrescription? left;
  String prescriptionNotes = '';
  for (final dynamic raw in prescriptionRows) {
    final Map<String, dynamic> eye = Map<String, dynamic>.from(raw as Map);
    final EyePrescription value = EyePrescription(
      sph: _double(eye['sph']),
      cyl: _double(eye['cyl']),
      axis: _int(eye['axis']),
      add: _double(eye['add_power']),
      pd: _double(eye['pd']),
    );
    if (_text(eye['eye']) == 'left') {
      left = value;
    } else {
      right = value;
    }
  }

  final dynamic repairRow = map['repair'];
  RepairDetails? repair;
  if (repairRow is Map) {
    final Map<String, dynamic> value = Map<String, dynamic>.from(repairRow);
    repair = RepairDetails(
      glassesType: _text(value['glasses_type']),
      fault: _text(value['fault']),
      deliveryDate: value['delivery_date'] == null
          ? null
          : _date(value['delivery_date']),
      notes: _text(value['notes']),
    );
    prescriptionNotes = _text(value['notes']);
  }

  final dynamic staffRow = map['staff'];
  final String createdByName =
      staffRow is Map ? _text(staffRow['name']) : '';

  return Order(
    id: _text(map['id']),
    orderNo: _int(map['order_no']) ?? 0,
    customerName: _text(map['customer_name']),
    customerPhone: _text(map['customer_phone']),
    type: _typeByDb[_text(map['type'])] ?? OrderType.prescription,
    status: _statusByDb[_text(map['status'])] ?? OrderStatus.pending,
    lines: lines,
    discount: money(map['discount']),
    paymentState:
        _paymentByDb[_text(map['payment_state'])] ?? PaymentState.unpaid,
    amountPaid: money(map['amount_paid']),
    createdAt: _date(map['created_at']),
    createdById: _text(map['created_by']),
    createdByName: createdByName,
    prescription: (right == null && left == null)
        ? null
        : Prescription(
            right: right ?? const EyePrescription(),
            left: left ?? const EyePrescription(),
            notes: prescriptionNotes,
          ),
    repair: repair,
    notes: _text(map['notes']),
    promisedAt: map['promised_at'] == null ? null : _date(map['promised_at']),
  );
}

Expense expenseFromRow(dynamic row) {
  final Map<String, dynamic> map = Map<String, dynamic>.from(row as Map);
  final dynamic staffRow = map['staff'];
  return Expense(
    id: _text(map['id']),
    description: _text(map['description']),
    category: _text(map['category']),
    amount: money(map['amount']),
    date: _date(map['expense_date']),
    enteredByName: staffRow is Map ? _text(staffRow['name']) : '',
  );
}
