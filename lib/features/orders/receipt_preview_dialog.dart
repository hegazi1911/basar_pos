import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/exports.dart';
import '../../app/format.dart';
import '../../app/printing.dart';
import '../../app/receipt_html.dart';
import '../../app/theme.dart';
import '../../data/models/models.dart';

/// 80 mm at 96 dpi. The preview is the same width as the paper, so what he
/// sees is what comes out.
const double kReceiptWidth = 302;

/// Opens the receipt: a paper-width preview, then the browser's print dialog.
Future<void> showReceiptPreview(BuildContext context, Order order) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) => ReceiptPreviewDialog(order: order),
  );
}

class ReceiptPreviewDialog extends StatelessWidget {
  const ReceiptPreviewDialog({super.key, required this.order});

  final Order order;

  /// The bundled font, resolved against the page URL so the printed document
  /// uses the same Arabic face as the app.
  String get _fontUrl => kIsWeb
      ? Uri.base
          .resolve('assets/assets/fonts/IBMPlexSansArabic-Regular.ttf')
          .toString()
      : '';

  Future<void> _print(BuildContext context) async {
    final bool opened = await printHtmlDocument(receiptHtml(order, fontUrl: _fontUrl));
    if (!context.mounted) {
      return;
    }
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الطباعة متاحة من نسخة الويب')),
      );
    }
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: Exports.orderReceipt(order)));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('اتنسخ إيصال أوردر #${order.orderNo}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 760),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'الإيصال',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Flexible(
                child: SingleChildScrollView(
                  child: Center(
                    child: Container(
                      width: kReceiptWidth,
                      padding: const EdgeInsets.fromLTRB(11, 12, 11, 16),
                      color: Colors.white,
                      child: _ReceiptBody(order: order),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _print(context),
                      icon: const Icon(Icons.print_outlined, size: 18),
                      label: const Text('طباعة'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () => _copy(context),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.border),
                    ),
                    icon: const Icon(Icons.copy_all_outlined, size: 18),
                    label: const Text('نسخ'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The receipt itself: black on white, no fills, the same sections the printed
/// HTML document has.
class _ReceiptBody extends StatelessWidget {
  const _ReceiptBody({required this.order});

  final Order order;

  static const TextStyle _base = TextStyle(
    color: Colors.black,
    fontSize: 11,
    height: 1.55,
    fontFamily: 'IBM Plex Sans Arabic',
  );

  @override
  Widget build(BuildContext context) {
    final Prescription? prescription = order.prescription;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text(
          'بصار',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.black,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            fontFamily: 'IBM Plex Sans Arabic',
          ),
        ),
        const Text(
          'نظام إدارة متاجر النظارات',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.black,
            fontSize: 9,
            fontFamily: 'IBM Plex Sans Arabic',
          ),
        ),
        const _Dash(),
        _row('أوردر #${order.orderNo}', Fmt.dateTime(order.createdAt)),
        _row('العميل', order.customerName),
        if (order.customerPhone.isNotEmpty)
          _row('الموبايل', order.customerPhone),
        const _Dash(),
        for (final OrderLine line in order.lines) ...<Widget>[
          Text(
            line.description,
            style: _base.copyWith(fontWeight: FontWeight.w700),
          ),
          _row(
            '${line.quantity} × ${Fmt.money(line.unitPrice)}',
            Fmt.money(line.total),
          ),
          if (line.lensSpecSummary.isNotEmpty)
            Text(
              line.lensSpecSummary,
              style: _base.copyWith(fontSize: 9),
            ),
          const SizedBox(height: 3),
        ],
        if (prescription != null && !prescription.isEmpty) ...<Widget>[
          const _Dash(),
          Text(
            'الروشتة',
            style: _base.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          _rx(prescription),
        ],
        const _Dash(),
        _row('الإجمالي', Fmt.money(order.total), bold: true, size: 14),
        _row('المدفوع', Fmt.money(order.amountPaid)),
        _row('الباقي', Fmt.money(order.remaining)),
        const _Dash(),
        _row('الموظف', order.createdByName, small: true),
        const SizedBox(height: 6),
        const Text(
          'شكرًا لزيارتكم — بصار',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.black,
            fontSize: 10,
            fontFamily: 'IBM Plex Sans Arabic',
          ),
        ),
      ],
    );
  }

  Widget _rx(Prescription prescription) {
    String cell(EyePrescription eye, String column) {
      switch (column) {
        case 'SPH':
          return eye.sph == null ? '—' : '${eye.sph}';
        case 'CYL':
          return eye.cyl == null ? '—' : '${eye.cyl}';
        case 'AXIS':
          return eye.axis == null ? '—' : '${eye.axis}';
        case 'ADD':
          return eye.add == null ? '—' : '${eye.add}';
        case 'PD':
          return eye.pd == null ? '—' : '${eye.pd}';
      }
      return '—';
    }

    const List<String> columns = <String>['SPH', 'CYL', 'AXIS', 'ADD', 'PD'];
    Widget cellText(String value) => Text(
          value,
          textAlign: TextAlign.center,
          style: _base.copyWith(fontSize: 9),
        );

    return Table(
      border: TableBorder.all(color: Colors.black, width: 0.6),
      children: <TableRow>[
        TableRow(
          children: <Widget>[
            cellText('العين'),
            for (final String column in columns) cellText(column),
          ],
        ),
        TableRow(
          children: <Widget>[
            cellText('يمين'),
            for (final String column in columns)
              cellText(cell(prescription.right, column)),
          ],
        ),
        TableRow(
          children: <Widget>[
            cellText('شمال'),
            for (final String column in columns)
              cellText(cell(prescription.left, column)),
          ],
        ),
      ],
    );
  }

  Widget _row(
    String label,
    String value, {
    bool bold = false,
    bool small = false,
    double size = 11,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: _base.copyWith(
              fontSize: small ? 9 : size,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        Text(
          value,
          style: _base.copyWith(
            fontSize: small ? 9 : size,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _Dash extends StatelessWidget {
  const _Dash();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.8,
      margin: const EdgeInsets.symmetric(vertical: 6),
      color: Colors.black,
    );
  }
}
