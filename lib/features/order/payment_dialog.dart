import 'package:flutter/material.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../data/models/models.dart';

/// What the cashier chose in the payment dialog.
class PaymentOutcome {
  const PaymentOutcome({
    required this.method,
    required this.amountPaid,
    required this.printReceipt,
    required this.shareReceipt,
  });

  final PaymentMethod method;
  final int amountPaid;
  final bool printReceipt;
  final bool shareReceipt;
}

Future<PaymentOutcome?> showPaymentDialog(
  BuildContext context, {
  required String customerName,
  required String customerPhone,
  required int total,
}) {
  return showDialog<PaymentOutcome>(
    context: context,
    builder: (BuildContext context) => _PaymentDialog(
      customerName: customerName,
      customerPhone: customerPhone,
      total: total,
    ),
  );
}

class _PaymentDialog extends StatefulWidget {
  const _PaymentDialog({
    required this.customerName,
    required this.customerPhone,
    required this.total,
  });

  final String customerName;
  final String customerPhone;
  final int total;

  @override
  State<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<_PaymentDialog> {
  late final TextEditingController _amount =
      TextEditingController(text: Fmt.moneyInput(widget.total));
  PaymentMethod _method = PaymentMethod.cash;
  bool _print = true;
  bool _share = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int get _paid => Fmt.parseMoney(_amount.text);

  int get _remaining {
    final int value = widget.total - _paid;
    return value < 0 ? 0 : value;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'إتمام الدفع',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _row('العميل', widget.customerName),
                _row(
                  'الموبايل',
                  widget.customerPhone.isEmpty
                      ? '—'
                      : widget.customerPhone,
                ),
                const Divider(height: 24, color: AppColors.border),
                _row('إجمالي الطلب', Fmt.money(widget.total), bold: true),
                const SizedBox(height: 14),
                TextField(
                  controller: _amount,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'المبلغ المدفوع',
                    suffixText: 'ج.م',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                _row(
                  'الباقي',
                  Fmt.money(_remaining),
                  bold: true,
                  color: _remaining > 0 ? AppColors.danger : AppColors.success,
                ),
                const SizedBox(height: 18),
                const Text(
                  'طريقة الدفع',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    for (final PaymentMethod method in PaymentMethod.values)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(Labels.paymentMethod(method)),
                          selected: _method == method,
                          onSelected: (_) =>
                              setState(() => _method = method),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text(
                    'طباعة الإيصال',
                    style: TextStyle(fontSize: 13),
                  ),
                  value: _print,
                  onChanged: (bool value) => setState(() => _print = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text(
                    'مشاركة الإيصال',
                    style: TextStyle(fontSize: 13),
                  ),
                  value: _share,
                  onChanged: (bool value) => setState(() => _share = value),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(
                    PaymentOutcome(
                      method: _method,
                      amountPaid: _paid,
                      printReceipt: _print,
                      shareReceipt: _share,
                    ),
                  ),
                  child: const Text('تأكيد الدفع'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 16 : 14,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
