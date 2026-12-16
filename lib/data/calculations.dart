import 'models/models.dart';

/// The one place the day's money is worked out. The dashboard, the shift card,
/// the reports screen and the transactions list all read these numbers, so a
/// figure cannot disagree with the list it came from.
class Figures {
  const Figures._();

  /// sales = sum of order totals, collected = sum of amounts paid,
  /// expenses = sum of the day's expenses, orderCount = orders created that day.
  static DayFigures forDay({
    required List<Order> orders,
    required List<Expense> expenses,
    required DateTime day,
  }) {
    int sales = 0;
    int collected = 0;
    int orderCount = 0;
    for (final Order order in orders) {
      if (!_sameDay(order.createdAt, day)) {
        continue;
      }
      sales += order.total;
      collected += order.amountPaid;
      orderCount++;
    }

    int expenseTotal = 0;
    for (final Expense expense in expenses) {
      if (!_sameDay(expense.date, day)) {
        continue;
      }
      expenseTotal += expense.amount;
    }

    return DayFigures(
      sales: sales,
      collected: collected,
      expenses: expenseTotal,
      orderCount: orderCount,
    );
  }

  /// What one shift collected: the paid amounts of the orders created while it
  /// was open.
  static int collectedInShift({
    required List<Order> orders,
    required DateTime openedAt,
    DateTime? closedAt,
  }) {
    final DateTime end = closedAt ?? DateTime.now();
    int total = 0;
    for (final Order order in orders) {
      final DateTime at = order.createdAt;
      if (at.isBefore(openedAt) || at.isAfter(end)) {
        continue;
      }
      total += order.amountPaid;
    }
    return total;
  }

  /// "أقل 33% من أمس" / "أعلى 12% من أمس" / "زي أمس", or empty when there is
  /// nothing to compare against.
  static String comparedToYesterday(int today, int yesterday) {
    if (yesterday <= 0) {
      return '';
    }
    if (today == yesterday) {
      return 'زي أمس';
    }
    final int difference = today - yesterday;
    final int percent = ((difference.abs() * 100) / yesterday).round();
    if (percent == 0) {
      return 'زي أمس';
    }
    return '${difference > 0 ? 'أعلى' : 'أقل'} $percent% من أمس';
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
