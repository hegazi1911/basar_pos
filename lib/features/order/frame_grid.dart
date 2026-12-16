import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

/// The frame models to pick from: name, code and price on each card.
class FrameGrid extends StatefulWidget {
  const FrameGrid({
    super.key,
    required this.selectedId,
    required this.onSelect,
  });

  final String? selectedId;
  final ValueChanged<CatalogItem> onSelect;

  @override
  State<FrameGrid> createState() => _FrameGridState();
}

class _FrameGridState extends State<FrameGrid> {
  Future<List<CatalogItem>>? _frames;
  bool _started = false;
  final TextEditingController _search = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _load() {
    setState(() {
      _frames = AppScope.of(context).catalog.frames(query: _search.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        TextField(
          controller: _search,
          decoration: const InputDecoration(
            hintText: 'دور على موديل أو كود',
            prefixIcon: Icon(Icons.search, size: 18),
            isDense: true,
          ),
          onChanged: (_) => _load(),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<CatalogItem>>(
          future: _frames,
          builder: (
            BuildContext context,
            AsyncSnapshot<List<CatalogItem>> snapshot,
          ) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: LinearProgressIndicator(),
              );
            }
            final List<CatalogItem> frames =
                snapshot.data ?? const <CatalogItem>[];
            if (frames.isEmpty) {
              return const EmptyState(
                icon: Icons.search_off,
                title: 'مفيش موديل بالاسم ده',
              );
            }
            return LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final int perRow = constraints.maxWidth >= 760
                    ? 4
                    : (constraints.maxWidth >= 520 ? 3 : 2);
                const double spacing = 10;
                final double width =
                    (constraints.maxWidth - spacing * (perRow - 1)) / perRow;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: <Widget>[
                    for (final CatalogItem frame in frames)
                      SizedBox(
                        width: width,
                        child: _FrameCard(
                          frame: frame,
                          selected: frame.id == widget.selectedId,
                          onTap: () => widget.onSelect(frame),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _FrameCard extends StatelessWidget {
  const _FrameCard({
    required this.frame,
    required this.selected,
    required this.onTap,
  });

  final CatalogItem frame;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool out = frame.quantity <= 0;

    return Material(
      color: selected ? AppColors.primarySoft : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: out ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.remove_red_eye,
                    size: 16,
                    color: out ? AppColors.textMuted : AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      frame.code,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  if (selected)
                    const Icon(
                      Icons.check_circle,
                      size: 15,
                      color: AppColors.primary,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                frame.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                Fmt.money(frame.salePrice),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: out ? AppColors.textMuted : AppColors.primary,
                ),
              ),
              if (out)
                const Text(
                  'خلص من المخزن',
                  style: TextStyle(fontSize: 10, color: AppColors.danger),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
