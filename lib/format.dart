/// Small formatting helpers shared by the screens.
class Format {
  const Format._();

  /// Money as stored in Postgres numeric columns, shown with two decimals.
  static String money(Object? value) {
    final num amount = value is num ? value : 0;
    return '${amount.toStringAsFixed(2)} EGP';
  }

  /// Turns a Postgres `timestamp with time zone` string into a short local date.
  static String dateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return '-';
    }
    final DateTime? parsed = DateTime.tryParse(value);
    if (parsed == null) {
      return value;
    }
    final DateTime local = parsed.toLocal();
    final String minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:$minute';
  }

  /// `prescription` -> `Prescription`.
  static String label(Object? value) {
    final String text = value?.toString() ?? '';
    if (text.isEmpty) {
      return '-';
    }
    return text
        .split('_')
        .map((String part) => part.isEmpty
            ? part
            : '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}
