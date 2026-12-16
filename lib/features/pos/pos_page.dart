import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import 'eye_fields.dart';
import 'frame_picker.dart';
import 'line_items_card.dart';
import 'payment_sheet.dart';

/// The POS flow: customer, order type, type-specific details, basket, totals,
/// then save with or without taking money.
class PosPage extends StatefulWidget {
  const PosPage({super.key, required this.onSaved});

  final VoidCallback onSaved;

  @override
  State<PosPage> createState() => PosPageState();
}

class PosPageState extends State<PosPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  final TextEditingController _discount = TextEditingController();
  final TextEditingController _prescriptionNotes = TextEditingController();
  final TextEditingController _repairType = TextEditingController();
  final TextEditingController _repairFault = TextEditingController();
  final TextEditingController _repairNotes = TextEditingController();

  final GlobalKey<EyeFieldsState> _rightKey = GlobalKey<EyeFieldsState>();
  final GlobalKey<EyeFieldsState> _leftKey = GlobalKey<EyeFieldsState>();

  OrderType _type = OrderType.prescription;
  EyePrescription _right = const EyePrescription();
  EyePrescription _left = const EyePrescription();

  final List<OrderLine> _lines = <OrderLine>[];
  CatalogItem? _lens;
  CatalogItem? _frame;
  CatalogItem? _repairService;
  DateTime? _deliveryDate;

  List<CatalogItem> _lensOptions = const <CatalogItem>[];
  List<CatalogItem> _repairOptions = const <CatalogItem>[];

  bool _saving = false;
  bool _loaded = false;
  int _lineSeq = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      _loadOptions();
    }
  }

  Future<void> _loadOptions() async {
    final AppServices services = AppScope.of(context);
    final List<CatalogItem> lenses = await services.catalog.lensOptions();
    final List<CatalogItem> repairs = await services.catalog.repairServices();
    if (!mounted) {
      return;
    }
    setState(() {
      _lensOptions = lenses;
      _repairOptions = repairs;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _notes.dispose();
    _discount.dispose();
    _prescriptionNotes.dispose();
    _repairType.dispose();
    _repairFault.dispose();
    _repairNotes.dispose();
    super.dispose();
  }

  /// Clears the form after an order is saved.
  void reset() {
    setState(() {
      _name.clear();
      _phone.clear();
      _notes.clear();
      _discount.clear();
      _prescriptionNotes.clear();
      _repairType.clear();
      _repairFault.clear();
      _repairNotes.clear();
      _rightKey.currentState?.clear();
      _leftKey.currentState?.clear();
      _right = const EyePrescription();
      _left = const EyePrescription();
      _lines.clear();
      _lens = null;
      _frame = null;
      _repairService = null;
      _deliveryDate = null;
      _type = OrderType.prescription;
    });
  }

  int get _subtotal =>
      _lines.fold<int>(0, (int sum, OrderLine line) => sum + line.total);

  int get _discountValue {
    final int value = Fmt.parseMoney(_discount.text);
    return value > _subtotal ? _subtotal : value;
  }

  int get _total {
    final int value = _subtotal - _discountValue;
    return value < 0 ? 0 : value;
  }

  OrderLine _newLine(CatalogItem item) {
    _lineSeq++;
    return OrderLine(
      id: 'line-$_lineSeq',
      description: item.name,
      quantity: 1,
      unitPrice: item.salePrice,
      catalogItemId: item.id,
    );
  }

  void _selectLens(CatalogItem lens) {
    setState(() {
      _lens = lens;
      if (!_lines.any((OrderLine line) => line.catalogItemId == lens.id)) {
        _lines.add(_newLine(lens));
      }
    });
  }

  void _selectRepairService(CatalogItem service) {
    setState(() {
      _repairService = service;
      if (!_lines.any((OrderLine line) => line.catalogItemId == service.id)) {
        _lines.add(_newLine(service));
      }
    });
  }

  Future<void> _pickFrame() async {
    final CatalogItem? picked = await showFramePicker(context);
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      final String? previousId = _frame?.id;
      if (previousId != null) {
        _lines.removeWhere(
          (OrderLine line) => line.catalogItemId == previousId,
        );
      }
      _frame = picked;
      _lines.add(_newLine(picked));
    });
  }

  void _setQuantity(String lineId, int quantity) {
    final int index =
        _lines.indexWhere((OrderLine line) => line.id == lineId);
    if (index < 0) {
      return;
    }
    setState(() => _lines[index] = _lines[index].copyWith(quantity: quantity));
  }

  void _removeLine(String lineId) {
    final int index =
        _lines.indexWhere((OrderLine line) => line.id == lineId);
    if (index < 0) {
      return;
    }
    final String? catalogId = _lines[index].catalogItemId;
    setState(() {
      _lines.removeAt(index);
      if (_lens?.id == catalogId) {
        _lens = null;
      }
      if (_frame?.id == catalogId) {
        _frame = null;
      }
      if (_repairService?.id == catalogId) {
        _repairService = null;
      }
    });
  }

  Future<void> _pickDeliveryDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate ?? now.add(const Duration(days: 2)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _deliveryDate = picked);
    }
  }

  String? _validate() {
    if (_name.text.trim().isEmpty) {
      return 'اكتب اسم العميل';
    }
    if (_lines.isEmpty) {
      return 'ضيف صنف واحد على الأقل';
    }
    if (_type == OrderType.repair && _repairType.text.trim().isEmpty) {
      return 'اكتب نوع النضارة اللي بتتصنع';
    }
    return null;
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save({required bool collect}) async {
    if (_saving) {
      return;
    }
    final String? problem = _validate();
    if (problem != null) {
      _toast(problem);
      return;
    }

    final AppServices services = AppScope.of(context);
    final Staff? staff = services.session.staff;
    if (staff == null) {
      return;
    }

    setState(() => _saving = true);
    try {
      PaymentResult? payment;
      if (collect) {
        payment = await showPaymentSheet(
          context,
          total: _total,
          alreadyPaid: 0,
        );
        if (payment == null) {
          return;
        }
      }

      final OrderDraft draft = OrderDraft(
        customerName: _name.text.trim(),
        customerPhone: _phone.text.trim(),
        type: _type,
        lines: List<OrderLine>.unmodifiable(_lines),
        discount: _discountValue,
        notes: _notes.text.trim(),
        prescription: _type == OrderType.prescription
            ? Prescription(
                right: _right,
                left: _left,
                notes: _prescriptionNotes.text.trim(),
              )
            : null,
        repair: _type == OrderType.repair
            ? RepairDetails(
                glassesType: _repairType.text.trim(),
                fault: _repairFault.text.trim(),
                deliveryDate: _deliveryDate,
                notes: _repairNotes.text.trim(),
              )
            : null,
      );

      Order order = await services.orders.createOrder(draft, createdBy: staff);
      if (payment != null && payment.amountPaid > 0) {
        order = await services.orders.recordPayment(
          order.id,
          state: payment.state,
          amountPaid: payment.amountPaid,
        );
      }
      if (!mounted) {
        return;
      }
      _toast('تم حفظ الأوردر #${order.orderNo}');
      widget.onSaved();
    } catch (error) {
      if (mounted) {
        _toast('مش قادر أحفظ الأوردر: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: <Widget>[
              _customerCard(),
              const SizedBox(height: 12),
              _typeCard(),
              const SizedBox(height: 12),
              if (_type == OrderType.prescription) _lensCard(),
              if (_type == OrderType.frames) _frameCard(),
              if (_type == OrderType.repair) _repairCard(),
              const SizedBox(height: 12),
              LineItemsCard(
                lines: _lines,
                onQuantityChanged: _setQuantity,
                onRemove: _removeLine,
              ),
              const SizedBox(height: 12),
              _totalsCard(),
            ],
          ),
        ),
        _bottomBar(),
      ],
    );
  }

  Widget _customerCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle('العميل'),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'اسم العميل',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'رقم الموبايل',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle('نوع الأوردر'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final OrderType type in OrderType.values)
                ChoiceChip(
                  label: Text(Fmt.orderType(type)),
                  selected: _type == type,
                  onSelected: (_) => setState(() => _type = type),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _lensCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle('العدسة والروشتة'),
          if (_lensOptions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: LinearProgressIndicator(),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final CatalogItem lens in _lensOptions)
                  ChoiceChip(
                    label: Text('${lens.name} · ${Fmt.amount(lens.salePrice)}'),
                    selected: _lens?.id == lens.id,
                    onSelected: (_) => _selectLens(lens),
                  ),
              ],
            ),
          const SizedBox(height: 14),
          EyeFields(
            key: _rightKey,
            side: EyeSide.right,
            onChanged: (EyePrescription value) => _right = value,
          ),
          const SizedBox(height: 12),
          EyeFields(
            key: _leftKey,
            side: EyeSide.left,
            onChanged: (EyePrescription value) => _left = value,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _prescriptionNotes,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'ملاحظات الروشتة',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _frameCard() {
    final CatalogItem? frame = _frame;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle('النضارة'),
          if (frame == null)
            OutlinedButton.icon(
              onPressed: _pickFrame,
              icon: const Icon(Icons.visibility),
              label: const Text('اختار موديل من المخزن'),
            )
          else
            Row(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: scheme.primary.withOpacity(0.1),
                  child: Icon(Icons.visibility, color: scheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        frame.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${frame.subtitle} · ${frame.code}',
                        style: TextStyle(
                          color: scheme.outline,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  Fmt.money(frame.salePrice),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                IconButton(
                  onPressed: _pickFrame,
                  icon: const Icon(Icons.swap_horiz, size: 20),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _repairCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle('تفاصيل التصليح'),
          TextField(
            controller: _repairType,
            decoration: const InputDecoration(labelText: 'نوع النضارة'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _repairFault,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'العيب',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: _pickDeliveryDate,
            borderRadius: BorderRadius.circular(14),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'تاريخ التسليم',
                suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
              ),
              child: Text(
                _deliveryDate == null ? 'مش محدد' : Fmt.date(_deliveryDate!),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _repairNotes,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'ملاحظات',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 14),
          const SectionTitle('خدمة التصليح'),
          if (_repairOptions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: LinearProgressIndicator(),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final CatalogItem service in _repairOptions)
                  ChoiceChip(
                    label: Text(
                      '${service.name} · ${Fmt.amount(service.salePrice)}',
                    ),
                    selected: _repairService?.id == service.id,
                    onSelected: (_) => _selectRepairService(service),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _totalsCard() {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SurfaceCard(
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(child: Text('الإجمالي قبل الخصم')),
              Text(Fmt.money(_subtotal)),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _discount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'خصم',
              suffixText: 'ج.م',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Divider(color: scheme.outlineVariant),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'الإجمالي',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                Fmt.money(_total),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bottomBar() {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'الإجمالي',
                    style: TextStyle(color: scheme.outline, fontSize: 11),
                  ),
                  Text(
                    Fmt.money(_total),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            OutlinedButton(
              onPressed: _saving ? null : () => _save(collect: false),
              child: const Text('حفظ'),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _saving ? null : () => _save(collect: true),
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('تحصيل'),
            ),
          ],
        ),
      ),
    );
  }
}
