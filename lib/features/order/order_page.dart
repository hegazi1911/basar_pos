import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../app/exports.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import 'basket_panel.dart';
import 'frame_grid.dart';
import 'payment_dialog.dart';
import 'prescription_table.dart';
import '../orders/receipt_preview_dialog.dart';

/// إنشاء طلب العميل: type, customer, prescription, frame, notes and the basket.
class OrderPage extends StatefulWidget {
  const OrderPage({super.key, required this.onSaved});

  final VoidCallback onSaved;

  @override
  State<OrderPage> createState() => OrderPageState();
}

class OrderPageState extends State<OrderPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  final TextEditingController _repairType = TextEditingController();
  final TextEditingController _repairFault = TextEditingController();
  final GlobalKey<PrescriptionTableState> _prescriptionKey =
      GlobalKey<PrescriptionTableState>();

  OrderType _type = OrderType.prescription;
  CatalogItem? _lens;
  String? _lensLineId;
  String _lensType = LensOptions.types.first;
  String _lensIndex = LensOptions.indexes.first;
  String _coating = LensOptions.coatings.first;
  String _tint = LensOptions.tints.first;
  Future<List<CatalogItem>>? _lensChoices;
  DateTime? _promisedDate;
  Prescription _prescription =
      const Prescription(right: EyePrescription(), left: EyePrescription());
  CatalogItem? _frame;
  DateTime? _deliveryDate;
  final List<OrderLine> _lines = <OrderLine>[];
  String _discount = '';
  int _orderNo = 0;
  int _seq = 0;
  bool _busy = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _loadOrderNo();
      _lensChoices = AppScope.of(context).catalog.lensOptions();
    }
  }

  Future<void> _loadOrderNo() async {
    final int value = await AppScope.of(context).orders.nextOrderNo();
    if (mounted) {
      setState(() => _orderNo = value);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _notes.dispose();
    _repairType.dispose();
    _repairFault.dispose();
    super.dispose();
  }

  int get _subtotal =>
      _lines.fold<int>(0, (int sum, OrderLine line) => sum + line.total);

  int get _discountValue {
    final int value = Fmt.parseMoney(_discount);
    return value > _subtotal ? _subtotal : value;
  }

  int get _total {
    final int value = _subtotal - _discountValue;
    return value < 0 ? 0 : value;
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _addLine(CatalogItem item) {
    final int index =
        _lines.indexWhere((OrderLine line) => line.catalogItemId == item.id);
    setState(() {
      if (index >= 0) {
        _lines[index] =
            _lines[index].copyWith(quantity: _lines[index].quantity + 1);
      } else {
        _seq++;
        _lines.add(
          OrderLine(
            id: 'line-$_seq',
            description: item.name,
            quantity: 1,
            unitPrice: item.salePrice,
            catalogItemId: item.id,
          ),
        );
      }
    });
  }

  /// المواصفات بتتحفظ على بند العدسة نفسه، واللي بيختارها هو اللي بيتبعت
  /// للمعمل.
  void _applyLensSpec() {
    final String? id = _lensLineId;
    if (id == null) {
      return;
    }
    final int index = _lines.indexWhere((OrderLine line) => line.id == id);
    if (index < 0) {
      return;
    }
    _lines[index] = _lines[index].copyWith(
      lensType: _lensType,
      lensIndex: _lensIndex,
      coating: _coating,
      tint: _tint,
    );
  }

  void _selectLens(CatalogItem item) {
    setState(() {
      _lens = item;
      _seq++;
      final OrderLine line = OrderLine(
        id: 'line-$_seq',
        description: item.name,
        quantity: 1,
        unitPrice: item.salePrice,
        catalogItemId: item.id,
      );
      // بند عدسة واحد بس: لو العميل غيّر العدسة بنستبدل البند مش نضيفه.
      if (_lensLineId != null) {
        _lines.removeWhere((OrderLine item) => item.id == _lensLineId);
      }
      _lensLineId = line.id;
      _lines.add(line);
      _applyLensSpec();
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
      if (_frame?.id == catalogId) {
        _frame = null;
      }
    });
  }

  Future<void> _pickPromisedDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _promisedDate ?? now.add(const Duration(days: 3)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _promisedDate = picked);
    }
  }

  Future<void> _pickDate() async {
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

  void _reset() {
    setState(() {
      _name.clear();
      _phone.clear();
      _notes.clear();
      _repairType.clear();
      _repairFault.clear();
      _prescriptionKey.currentState?.clear();
      _prescription =
          const Prescription(right: EyePrescription(), left: EyePrescription());
      _frame = null;
      _lens = null;
      _lensLineId = null;
      _deliveryDate = null;
      _promisedDate = null;
      _lines.clear();
      _discount = '';
      _type = OrderType.prescription;
      _seq = 0;
    });
    _loadOrderNo();
  }

  Future<void> _checkout() async {
    if (_busy) {
      return;
    }
    if (_name.text.trim().isEmpty) {
      _toast('اكتب اسم العميل');
      return;
    }
    if (_lines.isEmpty) {
      _toast('ضيف صنف واحد على الأقل');
      return;
    }

    final Staff? staff = AppScope.of(context).session.staff;
    if (staff == null) {
      return;
    }

    final PaymentOutcome? outcome = await showPaymentDialog(
      context,
      customerName: _name.text.trim(),
      customerPhone: _phone.text.trim(),
      total: _total,
    );
    if (outcome == null || !mounted) {
      return;
    }

    setState(() => _busy = true);
    try {
      final AppServices services = AppScope.of(context);
      final OrderDraft draft = OrderDraft(
        customerName: _name.text.trim(),
        customerPhone: _phone.text.trim(),
        type: _type,
        lines: List<OrderLine>.unmodifiable(_lines),
        discount: _discountValue,
        notes: _notes.text.trim(),
        promisedAt: _type == OrderType.repair ? _deliveryDate : _promisedDate,
        prescription: _type == OrderType.prescription ? _prescription : null,
        repair: _type == OrderType.repair
            ? RepairDetails(
                glassesType: _repairType.text.trim(),
                fault: _repairFault.text.trim(),
                deliveryDate: _deliveryDate,
              )
            : null,
      );

      Order order = await services.orders.createOrder(draft, createdBy: staff);
      order = await services.orders.recordPayment(
        order.id,
        state: outcome.amountPaid >= order.total
            ? PaymentState.paid
            : (outcome.amountPaid > 0 ? PaymentState.partial : PaymentState.unpaid),
        amountPaid: outcome.amountPaid,
      );

      if (!mounted) {
        return;
      }
      if (outcome.shareReceipt) {
        await Clipboard.setData(
          ClipboardData(text: Exports.orderReceipt(order)),
        );
      }
      _toast(
        outcome.shareReceipt
            ? 'تم حفظ الأوردر #${order.orderNo} ونسخ الإيصال'
            : 'تم حفظ الأوردر #${order.orderNo}',
      );
      if (outcome.printReceipt) {
        await showReceiptPreview(context, order);
      }
      _reset();
      widget.onSaved();
    } catch (error) {
      if (mounted) {
        _toast('مش قادر أحفظ الأوردر: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Widget form = SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _header(),
              const SizedBox(height: 16),
              _typeCards(),
              const SizedBox(height: 16),
              _customerCard(),
              if (_type == OrderType.prescription) ...<Widget>[
                const SizedBox(height: 16),
                _prescriptionCard(),
                const SizedBox(height: 16),
                _lensCard(),
              ],
              if (_type == OrderType.frames) ...<Widget>[
                const SizedBox(height: 16),
                _framesCard(),
              ],
              if (_type == OrderType.repair) ...<Widget>[
                const SizedBox(height: 16),
                _repairCard(),
              ],
              if (_type != OrderType.repair) ...<Widget>[
                const SizedBox(height: 16),
                _promisedCard(),
              ],
              const SizedBox(height: 16),
              _notesCard(),
            ],
          ),
        );

        final Widget basket = BasketPanel(
          lines: _lines,
          discount: _discount,
          onDiscountChanged: (String value) =>
              setState(() => _discount = value),
          onQuantityChanged: _setQuantity,
          onRemove: _removeLine,
          onCheckout: _checkout,
          busy: _busy,
          expanded: constraints.maxWidth >= 980,
        );

        if (constraints.maxWidth < 980) {
          return ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              form,
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: basket,
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              width: 340,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 24, 0, 24),
                child: basket,
              ),
            ),
            Expanded(child: form),
          ],
        );
      },
    );
  }

  Widget _header() {
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'إنشاء طلب العميل',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 2),
              Text(
                'أوردر #${_orderNo == 0 ? '...' : _orderNo} · ${Fmt.date(DateTime.now())}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const StatusPill(
          label: 'جديد',
          color: AppColors.primary,
          icon: Icons.fiber_new_outlined,
        ),
      ],
    );
  }

  Widget _typeCards() {
    final List<({OrderType type, String label, IconData icon})> options =
        <({OrderType type, String label, IconData icon})>[
      (
        type: OrderType.prescription,
        label: 'عدسات طبية',
        icon: Icons.visibility_outlined
      ),
      (type: OrderType.frames, label: 'نظارات', icon: Icons.remove_red_eye_outlined),
      (
        type: OrderType.repair,
        label: 'خدمة إصلاح',
        icon: Icons.build_outlined
      ),
    ];

    return Row(
      children: <Widget>[
        for (final ({OrderType type, String label, IconData icon}) option
            in options)
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: SurfaceCard(
                onTap: () => setState(() => _type = option.type),
                color: _type == option.type
                    ? AppColors.primarySoft
                    : Colors.white,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: <Widget>[
                    Icon(
                      option.icon,
                      size: 20,
                      color: _type == option.type
                          ? AppColors.primary
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        option.label,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _type == option.type
                              ? AppColors.primary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (_type == option.type)
                      const Icon(
                        Icons.check_circle,
                        size: 16,
                        color: AppColors.primary,
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _customerCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle('بيانات العميل'),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'اسم العميل',
                    prefixIcon: Icon(Icons.person_outline, size: 18),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'رقم الموبايل',
                    prefixIcon: Icon(Icons.phone_outlined, size: 18),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _prescriptionCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            'الروشتة',
            subtitle: 'أرقام كل عين على حدة',
          ),
          PrescriptionTable(
            key: _prescriptionKey,
            onChanged: (Prescription value) => _prescription = value,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'اترك الخانة فاضية لو مش مكتوبة في الروشتة',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _promisedCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            'التسليم',
            subtitle: 'التاريخ اللي العميل هيستلم فيه',
          ),
          InkWell(
            onTap: _pickPromisedDate,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'تاريخ التسليم',
                suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
              ),
              child: Text(
                _promisedDate == null
                    ? 'مش محدد'
                    : Fmt.date(_promisedDate!),
              ),
            ),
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
          SectionTitle(
            'العدسة',
            subtitle: _lens == null
                ? 'اختار العدسة من قايمة الأسعار'
                : '${_lens!.name} · ${Fmt.money(_lens!.salePrice)}',
          ),
          FutureBuilder<List<CatalogItem>>(
            future: _lensChoices,
            builder: (
              BuildContext context,
              AsyncSnapshot<List<CatalogItem>> snapshot,
            ) {
              final List<CatalogItem> items =
                  snapshot.data ?? const <CatalogItem>[];
              if (items.isEmpty) {
                return const Text(
                  'مفيش عدسات مسعّرة في المخزن',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                );
              }
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final CatalogItem item in items)
                    ChoiceChip(
                      selected: _lens?.id == item.id,
                      onSelected: (_) => _selectLens(item),
                      label: Text(
                        '${item.name} · ${Fmt.money(item.salePrice)}',
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _lens?.id == item.id
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                      selectedColor: AppColors.primarySoft,
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: _lens?.id == item.id
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                      showCheckmark: false,
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _specDropdown(
                  label: 'نوع العدسة',
                  value: _lensType,
                  options: LensOptions.types,
                  onChanged: (String value) {
                    setState(() => _lensType = value);
                    _applyLensSpec();
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _specDropdown(
                  label: 'معامل الانكسار',
                  value: _lensIndex,
                  options: LensOptions.indexes,
                  onChanged: (String value) {
                    setState(() => _lensIndex = value);
                    _applyLensSpec();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _specDropdown(
                  label: 'الطلاء',
                  value: _coating,
                  options: LensOptions.coatings,
                  onChanged: (String value) {
                    setState(() => _coating = value);
                    _applyLensSpec();
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _specDropdown(
                  label: 'الصبغة',
                  value: _tint,
                  options: LensOptions.tints,
                  onChanged: (String value) {
                    setState(() => _tint = value);
                    _applyLensSpec();
                  },
                ),
              ),
            ],
          ),
          if (_lens == null) ...<Widget>[
            const SizedBox(height: 8),
            const Text(
              'اختار العدسة الأول، والمواصفات هتتحفظ على بندها',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }

  Widget _specDropdown({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          isExpanded: true,
          items: <DropdownMenuItem<String>>[
            for (final String option in options)
              DropdownMenuItem<String>(
                value: option,
                child: Text(option),
              ),
          ],
          onChanged: (String? next) {
            if (next != null) {
              onChanged(next);
            }
          },
        ),
      ),
    );
  }

  Widget _framesCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionTitle(
            'موديل النظارة',
            subtitle: _frame == null
                ? 'اختار من المخزن'
                : '${_frame!.name} · ${_frame!.code}',
          ),
          FrameGrid(
            selectedId: _frame?.id,
            onSelect: (CatalogItem frame) {
              setState(() => _frame = frame);
              _addLine(frame);
            },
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
          const SectionTitle('تفاصيل الإصلاح'),
          TextField(
            controller: _repairType,
            decoration: const InputDecoration(labelText: 'نوع النظارة'),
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
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(12),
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
        ],
      ),
    );
  }

  Widget _notesCard() {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle('ملاحظات'),
          TextField(
            controller: _notes,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'أي تفاصيل تانية عن الطلب',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }
}
