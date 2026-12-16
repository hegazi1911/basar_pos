import 'package:flutter/material.dart';

import '../../app/format.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';

/// Asks how the order is being paid. Returns null when dismissed.
Future<PaymentResult?> showPaymentSheet(
  BuildContext context, {
  required int total,
  required int alreadyPaid,
}) {
  return showModalBottomSheet<PaymentResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext context) => _PaymentSheet(
      total: total,
      alreadyPaid: alreadyPaid,
    ),
  );
}

class _PaymentSheet extends StatefulWidget {
  const _PaymentSheet({required this.total, required this.alreadyPaid});

  final int total;
  final int alreadyPaid;

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  final TextEditingController _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int get _remaining {
    final int value = widget.total - widget.alreadyPaid;
    return value < 0 ? 0 : value;
  }

  void _payAll() {
    Navigator.of(context).pop(
      PaymentResult(state: PaymentState.paid, amountPaid: widget.total),
    );
  }

  void _payPartial() {
    final int amount = Fmt.parseMoney(_amount.text);
    if (amount <= 0) {
      return;
    }
    final int paid = widget.alreadyPaid + amount;
    Navigator.of(context).pop(
      PaymentResult(
        state: paid >= widget.total ? PaymentState.paid : PaymentState.partial,
        amountPaid: paid,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 4,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'تحصيل الدفع',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Text(
                'المطلوب',
                style: TextStyle(color: scheme.outline),
              ),
              const Spacer(),
              Text(
                Fmt.money(_remaining),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          if (widget.alreadyPaid > 0) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              'اتدفع قبل كده ${Fmt.money(widget.alreadyPaid)}',
              style: TextStyle(color: scheme.outline, fontSize: 12),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _payAll,
            icon: const Icon(Icons.payments_outlined),
            label: Text('دفع كامل المبلغ (${Fmt.money(_remaining)})'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'دفع جزئي',
              hintText: 'المبلغ اللي اتدفع دلوقتي',
              suffixText: 'ج.م',
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _payPartial,
            child: const Text('تسجيل المبلغ'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop(PaymentResult.later),
            child: const Text('دفع لاحقًا'),
          ),
        ],
      ),
    );
  }
}
