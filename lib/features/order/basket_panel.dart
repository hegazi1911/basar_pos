import 'package:flutter/material.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

/// The basket on the side of the order screen: lines, quantities, totals and
/// the pay button.
class BasketPanel extends StatelessWidget {
  const BasketPanel({
    super.key,
    required this.lines,
    required this.discount,
    required this.onDiscountChanged,
    required this.onQuantityChanged,
    required this.onRemove,
    required this.onCheckout,
    required this.busy,
    required this.expanded,
  });

  final List<OrderLine> lines;
  final String discount;
  final ValueChanged<String> onDiscountChanged;
  final void Function(String lineId, int quantity) onQuantityChanged;
  final void Function(String lineId) onRemove;
  final VoidCallback onCheckout;
  final bool busy;
  final bool expanded;

  int get subtotal =>
      lines.fold<int>(0, (int sum, OrderLine line) => sum + line.total);

  int get discountValue {
    final int value = Fmt.parseMoney(discount);
    return value > subtotal ? subtotal : value;
  }

  int get total {
    final int value = subtotal - discountValue;
    return value < 0 ? 0 : value;
  }

  @override
  Widget build(BuildContext context) {
    final Widget list = lines.isEmpty
        ? const EmptyState(
            icon: Icons.shopping_basket_outlined,
            title: 'السلة فاضية',
            subtitle: 'اختار عدسة أو إطار أو خدمة',
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final OrderLine line in lines) _lineRow(line),
            ],
          );

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionTitle(
            'السلة',
            subtitle: '${lines.length} صنف',
            trailing: StatusPill(
              label: Fmt.money(total),
              color: AppColors.primary,
            ),
          ),
          if (expanded) Expanded(child: SingleChildScrollView(child: list))
          else list,
          const Divider(height: 20, color: AppColors.border),
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'الإجمالي قبل الخصم',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ),
              Text(Fmt.money(subtotal)),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            initialValue: discount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'خصم',
              suffixText: 'ج.م',
              isDense: true,
            ),
            onChanged: onDiscountChanged,
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'الإجمالي',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                Fmt.money(total),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: busy || lines.isEmpty ? null : onCheckout,
              icon: const Icon(Icons.payments_outlined, size: 18),
              label: const Text('إتمام الدفع'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _lineRow(OrderLine line) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  line.description,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => onRemove(line.id),
                icon: const Icon(
                  Icons.close,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          Row(
            children: <Widget>[
              _Stepper(
                quantity: line.quantity,
                onChanged: (int value) => onQuantityChanged(line.id, value),
              ),
              const Spacer(),
              Text(
                Fmt.money(line.total),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.quantity, required this.onChanged});

  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          InkWell(
            onTap: quantity > 1 ? () => onChanged(quantity - 1) : null,
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.remove, size: 14),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '$quantity',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          InkWell(
            onTap: () => onChanged(quantity + 1),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.add, size: 14),
            ),
          ),
        ],
      ),
    );
  }
}
