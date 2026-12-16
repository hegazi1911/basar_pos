import 'package:flutter/material.dart';

import '../../app/format.dart';
import '../../data/models/models.dart';

/// The per-eye prescription form: SPH, CYL, AXIS, ADD, PD.
///
/// Owns its text controllers and reports the parsed numbers upwards, so the
/// POS page never has to hold ten controllers.
class EyeFields extends StatefulWidget {
  const EyeFields({
    super.key,
    required this.side,
    required this.onChanged,
  });

  final EyeSide side;
  final ValueChanged<EyePrescription> onChanged;

  @override
  State<EyeFields> createState() => EyeFieldsState();
}

class EyeFieldsState extends State<EyeFields> {
  final TextEditingController _sph = TextEditingController();
  final TextEditingController _cyl = TextEditingController();
  final TextEditingController _axis = TextEditingController();
  final TextEditingController _add = TextEditingController();
  final TextEditingController _pd = TextEditingController();

  EyePrescription get value => EyePrescription.fromInput(
        sph: _sph.text,
        cyl: _cyl.text,
        axis: _axis.text,
        add: _add.text,
        pd: _pd.text,
      );

  @override
  void dispose() {
    _sph.dispose();
    _cyl.dispose();
    _axis.dispose();
    _add.dispose();
    _pd.dispose();
    super.dispose();
  }

  void clear() {
    _sph.clear();
    _cyl.clear();
    _axis.clear();
    _add.clear();
    _pd.clear();
    widget.onChanged(value);
  }

  void _emit() => widget.onChanged(value);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              Fmt.eye(widget.side),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Text(
              value.summary,
              style: TextStyle(color: scheme.outline, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _numberField(_sph, 'SPH'),
            _numberField(_cyl, 'CYL'),
            _numberField(_axis, 'AXIS', decimal: false),
            _numberField(_add, 'ADD'),
            _numberField(_pd, 'PD'),
          ],
        ),
      ],
    );
  }

  Widget _numberField(
    TextEditingController controller,
    String label, {
    bool decimal = true,
  }) {
    return SizedBox(
      width: 82,
      child: TextField(
        controller: controller,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.numberWithOptions(
          decimal: decimal,
          signed: true,
        ),
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        ),
        onChanged: (_) => _emit(),
      ),
    );
  }
}
