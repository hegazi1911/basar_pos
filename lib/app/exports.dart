import '../data/models/models.dart';
import 'format.dart';

/// Text builders for the receipt and the exports.
///
/// There is no printer or file-sharing plugin in this version, so the screens
/// put these strings on the clipboard and say so. The strings are the real
/// content a thermal printer or a CSV file will get later.
class Exports {
  const Exports._();

  static String orderReceipt(Order order) {
    final StringBuffer buffer = StringBuffer()
      ..writeln('بصار - نقطة بيع النظارات')
      ..writeln('========================')
      ..writeln('أوردر #${order.orderNo}')
      ..writeln(Fmt.dateTime(order.createdAt))
      ..writeln('العميل: ${order.customerName}')
      ..writeln('الموبايل: ${order.customerPhone}')
      ..writeln('------------------------');
    for (final OrderLine line in order.lines) {
      buffer.writeln('${line.description} × ${line.quantity}');
      buffer.writeln('   ${Fmt.money(line.total)}');
    }
    buffer
      ..writeln('------------------------')
      ..writeln('الإجمالي قبل الخصم: ${Fmt.money(order.subtotal)}');
    if (order.discount > 0) {
      buffer.writeln('الخصم: ${Fmt.money(order.discount)}');
    }
    buffer
      ..writeln('الإجمالي: ${Fmt.money(order.total)}')
      ..writeln('اتدفع: ${Fmt.money(order.amountPaid)}')
      ..writeln('الباقي: ${Fmt.money(order.remaining)}')
      ..writeln('========================')
      ..writeln('شكرًا لزيارتكم');
    return buffer.toString();
  }

  static String dailyReceipt(DailyReport report) {
    final StringBuffer buffer = StringBuffer()
      ..writeln('تقرير يوم ${Fmt.date(report.day)}')
      ..writeln('========================')
      ..writeln('عدد الأوردرات: ${report.orderCount}')
      ..writeln('إجمالي المبيعات: ${Num2.withCurrency(report.revenue)}')
      ..writeln('المحصّل: ${Num2.withCurrency(report.collected)}')
      ..writeln('الآجل: ${Num2.withCurrency(report.credit)}')
      ..writeln('المصروفات: ${Num2.withCurrency(report.expenses)}')
      ..writeln('صافي اليوم: ${Num2.withCurrency(report.net)}')
      ..writeln('------------------------');
    for (final TransactionEntry entry in report.entries) {
      buffer.writeln(
        '${Fmt.time(entry.at)}  ${entry.title}  '
        '${Labels.signed(entry.amount)}',
      );
    }
    buffer
      ..writeln('========================')
      ..writeln('بصار POS');
    return buffer.toString();
  }

  /// The monthly statement as CSV, with a byte order mark so Excel opens the
  /// Arabic columns correctly.
  static String monthlyCsv(DateTime month, MonthlySummary summary) {
    final StringBuffer buffer = StringBuffer()
      ..writeln('البند,القيمة')
      ..writeln('الشهر,${Labels.month(month)}')
      ..writeln('عدد الأوردرات,${summary.orderCount}')
      ..writeln('إجمالي المبيعات,${Fmt.amount(summary.revenue)}')
      ..writeln('المصروفات,${Fmt.amount(summary.expenses)}')
      ..writeln('صافي الربح,${Fmt.amount(summary.profit)}');
    return buffer.toString();
  }
}
