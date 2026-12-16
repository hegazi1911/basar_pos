import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../data/models/models.dart';

/// The prescription grid: two rows (right eye, left eye) and the five columns
/// SPH, CYL, AXIS, ADD, PD.
class PrescriptionTable extends StatefulWidget {
  const PrescriptionTable({super.key, required this.onChanged});

  final ValueChanged<Prescription> onChanged;

  @override
  State<PrescriptionTable> createState() => PrescriptionTableState();
}

class PrescriptionTableState extends State<PrescriptionTable> {
  final Map<String, TextEditingController> _fields =
      <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    for (final EyeSide side in EyeSide.values) {
      for (final String column in _columns) {
        _fields[_key(side, column)] = TextEditingController();
      }
    }
  }

  static const List<String> _columns = <String>[
    'SPH',
    'CYL',
    'AXIS',
    'ADD',
    'PD',
  ];

  static String _key(EyeSide side, String column) =>
      '${side.name}-$column';

  @override
  void dispose() {
    for (final TextEditingController controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  EyePrescription _eye(EyeSide side) => EyePrescription.fromInput(
        sph: _fields[_key(side, 'SPH')]!.text,
        cyl: _fields[_key(side, 'CYL')]!.text,
        axis: _fields[_key(side, 'AXIS')]!.text,
        add: _fields[_key(side, 'ADD')]!.text,
        pd: _fields[_key(side, 'PD')]!.text,
      );

  Prescription get value =>
      Prescription(right: _eye(EyeSide.right), left: _eye(EyeSide.left));

  void clear() {
    for (final TextEditingController controller in _fields.values) {
      controller.clear();
    }
    widget.onChanged(value);
  }

  void _emit() => widget.onChanged(value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            const SizedBox(width: 84, child: Text('')),
            for (final String column in _columns)
              Expanded(
                child: Center(
                  child: Text(
                    column,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (final EyeSide side in EyeSide.values) ...<Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 84,
                  child: Text(
                    side == EyeSide.right ? 'اليمين' : 'الشمال',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                for (final String column in _columns)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: TextField(
                        controller: _fields[_key(side, column)],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: column != 'AXIS',
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 12,
                          ),
                        ),
                        onChanged: (_) => _emit(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
