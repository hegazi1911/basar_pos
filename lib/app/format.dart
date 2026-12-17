import '../data/models/models.dart';

/// Arabic labels and number formatting used across the screens.
class Fmt {
  const Fmt._();

  /// Money is stored in piastres. Shown as "1,250.00 ج.م".
  static String money(int piastres) {
    final int value = piastres < 0 ? -piastres : piastres;
    final String whole = (value ~/ 100).toString();
    final String fraction = (value % 100).toString().padLeft(2, '0');
    final String grouped = _group(whole);
    return '${piastres < 0 ? '-' : ''}$grouped.$fraction ج.م';
  }

  /// Same, without the currency suffix, for compact places like chips.
  static String amount(int piastres) {
    final String whole = (piastres ~/ 100).toString();
    final String fraction = (piastres % 100).toString().padLeft(2, '0');
    return '${_group(whole)}.$fraction';
  }

  static String _group(String digits) {
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  /// Parses what the cashier typed in an EGP field into piastres.
  static int parseMoney(String raw) {
    final String cleaned =
        raw.trim().replaceAll(',', '').replaceAll('٫', '.').replaceAll(' ', '');
    if (cleaned.isEmpty) {
      return 0;
    }
    final double? value = double.tryParse(cleaned);
    if (value == null || value <= 0) {
      return 0;
    }
    return (value * 100).round();
  }

  /// EGP text for an input field, or an empty string when there is nothing.
  static String moneyInput(int piastres) =>
      piastres == 0 ? '' : (piastres / 100).toStringAsFixed(2);

  static String date(DateTime value) {
    final String day = value.day.toString().padLeft(2, '0');
    final String month = value.month.toString().padLeft(2, '0');
    return '$day/$month/${value.year}';
  }

  static String dateTime(DateTime value) {
    final String hour = value.hour.toString().padLeft(2, '0');
    final String minute = value.minute.toString().padLeft(2, '0');
    return '${date(value)} - $hour:$minute';
  }

  static String time(DateTime value) {
    final String hour = value.hour.toString().padLeft(2, '0');
    final String minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static String orderType(OrderType type) {
    switch (type) {
      case OrderType.prescription:
        return 'عدسات طبية';
      case OrderType.frames:
        return 'نضارة';
      case OrderType.repair:
        return 'تصليح';
    }
  }

  static String orderStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'مستني';
      case OrderStatus.inProgress:
        return 'جاري التنفيذ';
      case OrderStatus.labOrdered:
        return 'في المعمل';
      case OrderStatus.labReceived:
        return 'وصل من المعمل';
      case OrderStatus.ready:
        return 'جاهز';
      case OrderStatus.delivered:
        return 'اتسلم';
      case OrderStatus.cancelled:
        return 'ملغي';
    }
  }

  static String paymentState(PaymentState state) {
    switch (state) {
      case PaymentState.unpaid:
        return 'غير مدفوع';
      case PaymentState.partial:
        return 'دفع جزئي';
      case PaymentState.paid:
        return 'مدفوع';
    }
  }

  static String role(StaffRole role) =>
      role == StaffRole.supervisor ? 'مشرف' : 'موظف';

  static String eye(EyeSide side) =>
      side == EyeSide.right ? 'العين اليمين' : 'العين الشمال';

  static String catalogKind(CatalogKind kind) {
    switch (kind) {
      case CatalogKind.lens:
        return 'عدسة';
      case CatalogKind.frame:
        return 'نضارة';
      case CatalogKind.repairService:
        return 'خدمة تصليح';
      case CatalogKind.accessory:
        return 'إكسسوار';
    }
  }
}

/// Extra labels the tablet screens need.
class Labels {
  const Labels._();

  static const List<String> expenseCategories = <String>[
    'تسويق',
    'كهرباء',
    'صيانة',
    'إيجار',
    'أخرى',
  ];

  static const List<String> stockCategories = <String>[
    'إطارات',
    'عدسات',
    'إكسسوارات',
    'خدمات',
  ];

  static const List<String> priceClassifications = <String>[
    'عدسات',
    'إطارات',
    'خدمات',
    'إكسسوارات',
  ];

  static const List<String> months = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String month(DateTime value) =>
      '${months[value.month - 1]} ${value.year}';

  /// "16 ديسمبر 2026", Latin digits.
  static String longDate(DateTime value) =>
      '${value.day} ${months[value.month - 1]} ${value.year}';

  static String paymentMethod(PaymentMethod method) =>
      method == PaymentMethod.cash ? 'نقدى' : 'بطاقة';

  static String shiftDuration(Duration duration) {
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes % 60;
    if (hours <= 0) {
      return '$minutes دقيقة';
    }
    return '$hours س $minutes د';
  }

  /// "+ 1,250 ج.م" for money in, "- 900 ج.م" for money out.
  static String signed(int piastres) {
    final String sign = piastres >= 0 ? '+' : '-';
    final int value = piastres >= 0 ? piastres : -piastres;
    return '$sign${Num2.withCurrency(value)}';
  }
}

/// Numbers for the design: Latin digits, thousands separators, no decimals
/// when the amount is a whole number of pounds.
class Num2 {
  const Num2._();

  static String pounds(int piastres) {
    final int value = piastres < 0 ? -piastres : piastres;
    final int whole = value ~/ 100;
    final int cents = value % 100;
    final String grouped = _group('$whole');
    final String body =
        cents == 0 ? grouped : '$grouped.${cents.toString().padLeft(2, '0')}';
    return '${piastres < 0 ? '-' : ''}$body';
  }

  static String withCurrency(int piastres) => '${pounds(piastres)} ج.م';

  static String count(int value) => _group('$value');

  static String _group(String digits) {
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

/// Clock and shift wording used on the dashboard.
class Clock {
  const Clock._();

  /// "09:00 ص" / "05:30 م", Latin digits.
  static String time(DateTime value) {
    final int hour24 = value.hour;
    final int hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final String suffix = hour24 < 12 ? 'ص' : 'م';
    final String hour = hour12.toString().padLeft(2, '0');
    final String minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute $suffix';
  }

  /// "اليوم 10:12 ص", "أمس 06:30 م", or "12 يناير" for older dates.
  static String listDate(DateTime value, {DateTime? now}) {
    final DateTime today = now ?? DateTime.now();
    final DateTime day = DateTime(value.year, value.month, value.day);
    final DateTime startOfToday = DateTime(today.year, today.month, today.day);
    final int difference = startOfToday.difference(day).inDays;

    if (difference == 0) {
      return 'اليوم ${time(value)}';
    }
    if (difference == 1) {
      return 'أمس ${time(value)}';
    }
    return '${value.day} ${Labels.months[value.month - 1]}';
  }

  /// صباحية / مسائية / ليلية, from the hour the shift started.
  static String shiftName(DateTime openedAt) {
    final int hour = openedAt.hour;
    if (hour >= 5 && hour < 12) {
      return 'صباحية';
    }
    if (hour >= 12 && hour < 18) {
      return 'مسائية';
    }
    return 'ليلية';
  }
}

/// الخيارات الثابتة لمواصفات العدسة. المخزن بيحفظ النص، والقوايم هنا عشان
/// الشاشة تختار من نفسه بدل ما كل واحد يكتب حاجة مختلفة.
class LensOptions {
  const LensOptions._();

  static const List<String> types = <String>[
    'سنجل فيجن',
    'بيفوكال',
    'بروجريسيف',
  ];
  static const List<String> indexes = <String>['1.56', '1.61', '1.67'];
  static const List<String> coatings = <String>[
    'بدون طلاء',
    'مضاد للانعكاس',
    'بلو كت',
    'مضاد للخدش',
  ];
  static const List<String> tints = <String>[
    'بدون صبغة',
    'بني فاتح',
    'رمادي',
    'فوتوكروميك',
  ];
}
