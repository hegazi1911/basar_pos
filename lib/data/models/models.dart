import 'dart:math' as math;

/// Everything the UI works with. Money is always an integer number of
/// piastres (1 EGP = 100 piastres) so totals never drift through floating
/// point rounding.
enum StaffRole { employee, supervisor }

enum OrderType { prescription, frames, repair }

enum OrderStatus {
  pending,
  inProgress,
  labOrdered,
  labReceived,
  ready,
  delivered,
  cancelled,
}

enum PaymentState { unpaid, partial, paid }

enum EyeSide { right, left }

enum CatalogKind { lens, frame, repairService, accessory }

enum PaymentMethod { cash, card }

class Staff {
  const Staff({
    required this.id,
    required this.name,
    required this.role,
    required this.branchName,
    required this.shift,
    this.salary = 0,
    this.isActive = true,
    this.jobTitle = '',
  });

  final String id;
  final String name;
  final StaffRole role;
  final String branchName;
  final String shift;

  /// Monthly salary in piastres.
  final int salary;
  final bool isActive;

  /// What the team table shows in the الدور column: موظف مبيعات, مدير الفرع.
  final String jobTitle;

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
    this.lensType = '',
    this.lensIndex = '',
    this.coating = '',
    this.tint = '',
  });

  final String id;
  final String description;
  final int quantity;

  /// Price in piastres.
  final int unitPrice;
  final String? catalogItemId;

  /// مواصفات العدسة: النوع، معامل الانكسار، الطلاء، الصبغة. Only lens lines
  /// carry these; the lab works from them, so they are stored per line, not
  /// as one note on the order.
  final String lensType;
  final String lensIndex;
  final String coating;
  final String tint;

  bool get hasLensSpec =>
      lensType.isNotEmpty ||
      lensIndex.isNotEmpty ||
      coating.isNotEmpty ||
      tint.isNotEmpty;

  /// "سنجل فيجن · 1.61 · بلو كت" — the parts that are set, in order.
  String get lensSpecSummary {
    final List<String> parts = <String>[
      if (lensType.isNotEmpty) lensType,
      if (lensIndex.isNotEmpty) lensIndex,
      if (coating.isNotEmpty) coating,
      if (tint.isNotEmpty) tint,
    ];
    return parts.join(' · ');
  }

  int get total => quantity * unitPrice;

  OrderLine copyWith({
    int? quantity,
    String? description,
    int? unitPrice,
    String? lensType,
    String? lensIndex,
    String? coating,
    String? tint,
  }) {
    return OrderLine(
      id: id,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      catalogItemId: catalogItemId,
      lensType: lensType ?? this.lensType,
      lensIndex: lensIndex ?? this.lensIndex,
      coating: coating ?? this.coating,
      tint: tint ?? this.tint,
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
    this.promisedAt,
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

  /// التاريخ اللي العميل هيستلم فيه. Drives the orders list and the late
  /// warning; repairs also carry it inside [repair].
  final DateTime? promisedAt;

  int get subtotal => lines.fold<int>(0, (int sum, OrderLine line) => sum + line.total);

  int get total => math.max(0, subtotal - discount);

  int get remaining => math.max(0, total - amountPaid);

  int get itemCount => lines.fold<int>(0, (int sum, OrderLine line) => sum + line.quantity);

  Order copyWith({
    OrderStatus? status,
    PaymentState? paymentState,
    int? amountPaid,
    List<OrderLine>? lines,
    DateTime? promisedAt,
  }) {
    return Order(
      id: id,
      orderNo: orderNo,
      customerName: customerName,
      customerPhone: customerPhone,
      type: type,
      status: status ?? this.status,
      lines: lines ?? this.lines,
      discount: discount,
      paymentState: paymentState ?? this.paymentState,
      amountPaid: amountPaid ?? this.amountPaid,
      createdAt: createdAt,
      createdById: createdById,
      createdByName: createdByName,
      prescription: prescription,
      repair: repair,
      notes: notes,
      promisedAt: promisedAt ?? this.promisedAt,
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

/// A shop expense: rent, electricity, marketing, maintenance, or other.
class Expense {
  const Expense({
    required this.id,
    required this.description,
    required this.category,
    required this.amount,
    required this.date,
    required this.enteredByName,
  });

  final String id;
  final String description;
  final String category;

  /// Amount in piastres.
  final int amount;
  final DateTime date;
  final String enteredByName;
}

/// The cash drawer for one shift.
class Shift {
  const Shift({
    required this.id,
    required this.openedAt,
    required this.openingCash,
    required this.collectedCash,
    required this.isOpen,
    required this.openedByName,
    this.title = '',
    this.sessionNo = 1,
    this.closedAt,
  });

  final String id;
  final DateTime openedAt;
  final DateTime? closedAt;

  /// Both in piastres.
  final int openingCash;
  final int collectedCash;
  final bool isOpen;
  final String openedByName;

  /// The row label in the shifts table: الوردية الصباحية, وردية أمس.
  final String title;

  /// Which shift of the day this is: الدور in the shifts table.
  final int sessionNo;

  /// What should be in the drawer now.
  int get expectedBalance => openingCash + collectedCash;

  Duration get duration =>
      (closedAt ?? DateTime.now()).difference(openedAt);
}

/// One row of "أحدث العمليات": money in from an order, money out from an
/// expense.
class TransactionEntry {
  const TransactionEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.at,
  });

  final String id;
  final String title;
  final String subtitle;

  /// Signed, in piastres: positive is money in, negative is money out.
  final int amount;
  final DateTime at;

  bool get isIncome => amount >= 0;
}

class MonthlySummary {
  const MonthlySummary({
    required this.revenue,
    required this.expenses,
    required this.salaries,
    required this.orderCount,
  });

  final int revenue;
  final int expenses;

  /// Sum of the staff's monthly salaries.
  final int salaries;
  final int orderCount;

  /// صافي الربح: sales minus expenses minus salaries.
  int get profit => revenue - expenses - salaries;
}

/// The day's money, computed in one place from orders and expenses.
///
/// sales      sum of the day's order totals
/// collected  sum of the amounts actually paid on those orders
/// credit     sales - collected (الآجل)
/// expenses   sum of the day's expenses
/// net        sales - expenses (صافي اليوم)
class DayFigures {
  const DayFigures({
    required this.sales,
    required this.collected,
    required this.expenses,
    required this.orderCount,
  });

  final int sales;
  final int collected;
  final int expenses;
  final int orderCount;

  int get credit => sales - collected;

  int get net => sales - expenses;

  int get averageOrder => orderCount == 0 ? 0 : sales ~/ orderCount;
}

/// The numbers behind one day's report.
class DailyReport {
  const DailyReport({
    required this.day,
    required this.figures,
    required this.entries,
    this.salesCaption = '',
    this.expensesCaption = '',
  });

  final DateTime day;
  final DayFigures figures;
  final List<TransactionEntry> entries;

  int get revenue => figures.sales;

  int get collected => figures.collected;

  int get expenses => figures.expenses;

  int get orderCount => figures.orderCount;

  int get credit => figures.credit;

  int get net => figures.net;

  /// Small captions under the KPI numbers, from the design's sample data.
  /// A real backend would replace them with a comparison to yesterday.
  final String salesCaption;
  final String expensesCaption;
}

/// One delivery of stock added to the shop.
class StockBatch {
  const StockBatch({
    required this.id,
    required this.batchNo,
    required this.supplier,
    required this.model,
    required this.category,
    required this.itemCount,
    required this.totalCost,
    required this.receivedAt,
  });

  final String id;
  final String batchNo;
  final String supplier;
  final String model;
  final String category;
  final int itemCount;

  /// Total paid for the batch, in piastres, after any discount.
  final int totalCost;
  final DateTime receivedAt;
}

/// How much stock one category holds, for the progress bars and the low-stock
/// warning.
class StockLevel {
  const StockLevel({
    required this.category,
    required this.quantity,
    required this.capacity,
    required this.lowThreshold,
  });

  final String category;
  final int quantity;
  final int capacity;
  final int lowThreshold;

  bool get isLow => quantity <= lowThreshold;

  double get ratio {
    if (capacity <= 0) {
      return 0;
    }
    final double value = quantity / capacity;
    return value > 1 ? 1 : value;
  }
}

/// One row of the price list.
class PriceEntry {
  const PriceEntry({
    required this.id,
    required this.classification,
    required this.name,
    required this.salePrice,
    required this.updatedAt,
    this.category = '',
  });

  final String id;

  /// الفئة: عدسات، إطارات، خدمات، إكسسوارات.
  final String classification;

  /// التصنيف داخل الفئة: سنجل فيجن، بلو كت، رجالي، حريمي...
  final String category;
  final String name;
  final int salePrice;
  final DateTime updatedAt;
}
