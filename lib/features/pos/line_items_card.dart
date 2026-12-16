import 'package:flutter/material.dart';

import '../../app/format.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

/// The basket: every line with a quantity stepper and a remove button.
class LineItemsCard extends StatelessWidget {
  const LineItemsCard({
    super.key,
    required this.lines,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  final List<OrderLine> lines;
  final void Function(String lineId, int quantity) onQuantityChanged;
  final void Function(String lineId) onRemove;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionTitle('الأصناف (${lines.length})'),
          if (lines.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'لسه مفيش أصناف. اختار عدسة أو إطار أو خدمة تصليح فوق.',
                style: TextStyle(color: scheme.outline, fontSize: 13),
              ),
            ),
          for (final OrderLine line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          line.description,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Fmt.money(line.unitPrice),
                          style: TextStyle(
                            color: scheme.outline,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _Stepper(
                    quantity: line.quantity,
                    onChanged: (int value) =>
                        onQuantityChanged(line.id, value),
                  ),
                  SizedBox(
                    width: 84,
                    child: Text(
                      Fmt.money(line.total),
                      textAlign: TextAlign.left,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    tooltip: 'حذف',
                    onPressed: () => onRemove(line.id),
                    icon: Icon(
                      Icons.close,
                      size: 18,
                      color: scheme.outline,
                    ),
                  ),
                ],
              ),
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
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _button(
            icon: Icons.remove,
            onTap: quantity > 1 ? () => onChanged(quantity - 1) : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '$quantity',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          _button(icon: Icons.add, onTap: () => onChanged(quantity + 1)),
        ],
      ),
    );
  }

  Widget _button({required IconData icon, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 16),
      ),
    );
  }
}
