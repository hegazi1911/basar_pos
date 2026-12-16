import 'dart:math' as math;

/// Everything the UI works with. Money is always an integer number of
/// piastres (1 EGP = 100 piastres) so totals never drift through floating
/// point rounding.
enum StaffRole { employee, supervisor }

enum OrderType { prescription, frames, repair }

enum OrderStatus { pending, inProgress, ready, delivered, cancelled }

enum PaymentState { unpaid, partial, paid }

enum EyeSide { right, left }

enum CatalogKind { lens, frame, repairService, accessory }

class Staff {
  const Staff({
    required this.id,
    required this.name,
    required this.role,
    required this.branchName,
    required this.shift,
  });

  final String id;
  final String name;
  final StaffRole role;
  final String branchName;
  final String shift;

  bool get isSupervisor => role == StaffRole.supervisor;
}

/// A sellable thing: a lens type, a frame model, a repair service, or an
/// accessory. Mirrors the stock item rows the real backend will return.
class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.code,
    required this.name,
    required this.kind,
    required this.salePrice,
    this.category = '',
    this.brand = '',
    this.color = '',
    this.quantity = 0,
  });

  final String id;
  final String code;
  final String name;
  final CatalogKind kind;

  /// Price in piastres.
  final int salePrice;
  final String category;
  final String brand;
  final String color;
  final int quantity;

  String get subtitle {
    final List<String> parts = <String>[
      if (brand.isNotEmpty) brand,
      if (color.isNotEmpty) color,
      if (category.isNotEmpty) category,
    ];
    return parts.join(' - ');
  }
}

/// One eye's prescription numbers. Empty values are "not written".
class EyePrescription {
  const EyePrescription({this.sph, this.cyl, this.axis, this.add, this.pd});

  final double? sph;
  final double? cyl;
  final int? axis;
  final double? add;
  final double? pd;

  bool get isEmpty =>
      sph == null && cyl == null && axis == null && add == null && pd == null;

  static EyePrescription fromInput({
    required String sph,
    required String cyl,
    required String axis,
    required String add,
    required String pd,
  }) {
    return EyePrescription(
      sph: _number(sph),
      cyl: _number(cyl),
      axis: _int(axis),
      add: _number(add),
      pd: _number(pd),
    );
  }

  static double? _number(String raw) {
    final String value = raw.trim().replaceAll(',', '.');
    if (value.isEmpty) {
      return null;
    }
    return double.tryParse(value);
  }

  static int? _int(String raw) {
    final String value = raw.trim();
    if (value.isEmpty) {
      return null;
    }
    return int.tryParse(value);
  }

  /// A compact one-line summary such as "SPH -1.25 · CYL -0.50 · AXIS 90".
  String get summary {
    final List<String> parts = <String>[
      if (sph != null) 'SPH ${_format(sph!)}',
      if (cyl != null) 'CYL ${_format(cyl!)}',
      if (axis != null) 'AXIS $axis',
      if (add != null) 'ADD ${_format(add!)}',
      if (pd != null) 'PD ${_format(pd!)}',
    ];
    return parts.isEmpty ? '—' : parts.join(' · ');
  }

  static String _format(double value) {
    final String text = value.toStringAsFixed(2);
    return text.endsWith('0') ? text.substring(0, text.length - 1) : text;
  }
}

class Prescription {
  const Prescription({
    required this.right,
    required this.left,
    this.notes = '',
  });

  final EyePrescription right;
  final EyePrescription left;
  final String notes;

  bool get isEmpty => right.isEmpty && left.isEmpty;
}

class OrderLine {
  const OrderLine({
    required this.id,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    this.catalogItemId,
  });

  final String id;
  final String description;
  final int quantity;

  /// Price in piastres.
  final int unitPrice;
  final String? catalogItemId;

  int get total => quantity * unitPrice;

  OrderLine copyWith({int? quantity, String? description, int? unitPrice}) {
    return OrderLine(
      id: id,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      catalogItemId: catalogItemId,
    );
  }
}

class RepairDetails {
  const RepairDetails({
    required this.glassesType,
    required this.fault,
    this.deliveryDate,
    this.notes = '',
  });

  final String glassesType;
  final String fault;
  final DateTime? deliveryDate;
  final String notes;
}

class Order {
  const Order({
    required this.id,
    required this.orderNo,
    required this.customerName,
    required this.customerPhone,
    required this.type,
    required this.status,
    required this.lines,
    required this.discount,
    required this.paymentState,
    required this.amountPaid,
    required this.createdAt,
    required this.createdById,
    required this.createdByName,
    this.prescription,
    this.repair,
    this.notes = '',
  });

  final String id;
  final int orderNo;
  final String customerName;
  final String customerPhone;
  final OrderType type;
  final OrderStatus status;
  final List<OrderLine> lines;

  /// Discount in piastres.
  final int discount;
  final PaymentState paymentState;
  final int amountPaid;
  final DateTime createdAt;
  final String createdById;
  final String createdByName;
  final Prescription? prescription;
  final RepairDetails? repair;
  final String notes;

  int get subtotal => lines.fold<int>(0, (int sum, OrderLine line) => sum + line.total);

  int get total => math.max(0, subtotal - discount);

  int get remaining => math.max(0, total - amountPaid);

  int get itemCount => lines.fold<int>(0, (int sum, OrderLine line) => sum + line.quantity);

  Order copyWith({
    OrderStatus? status,
    PaymentState? paymentState,
    int? amountPaid,
  }) {
    return Order(
      id: id,
      orderNo: orderNo,
      customerName: customerName,
      customerPhone: customerPhone,
      type: type,
      status: status ?? this.status,
      lines: lines,
      discount: discount,
      paymentState: paymentState ?? this.paymentState,
      amountPaid: amountPaid ?? this.amountPaid,
      createdAt: createdAt,
      createdById: createdById,
      createdByName: createdByName,
      prescription: prescription,
      repair: repair,
      notes: notes,
    );
  }
}

/// Totals for one day, used by the supervisor overview.
class SalesSummary {
  const SalesSummary({
    required this.orderCount,
    required this.revenue,
    required this.collected,
    required this.pendingCount,
  });

  final int orderCount;
  final int revenue;
  final int collected;
  final int pendingCount;

  int get averageOrder => orderCount == 0 ? 0 : revenue ~/ orderCount;
}
