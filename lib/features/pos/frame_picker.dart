import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/format.dart';
import '../../app/widgets.dart';
import '../../data/models/models.dart';

/// Lets the cashier pick a frame model from stock. Returns null when closed.
Future<CatalogItem?> showFramePicker(BuildContext context) {
  return showModalBottomSheet<CatalogItem>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (BuildContext context) => const FractionallySizedBox(
      heightFactor: 0.85,
      child: _FramePickerSheet(),
    ),
  );
}

class _FramePickerSheet extends StatefulWidget {
  const _FramePickerSheet();

  @override
  State<_FramePickerSheet> createState() => _FramePickerSheetState();
}

class _FramePickerSheetState extends State<_FramePickerSheet> {
  final TextEditingController _search = TextEditingController();
  Future<List<CatalogItem>>? _frames;
  bool _started = false;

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
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Column(
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: <Widget>[
              Text(
                'اختار موديل النضارة',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _search,
            decoration: const InputDecoration(
              hintText: 'دور بالاسم أو البراند أو الكود',
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
            onChanged: (_) => _load(),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: FutureBuilder<List<CatalogItem>>(
            future: _frames,
            builder: (
              BuildContext context,
              AsyncSnapshot<List<CatalogItem>> snapshot,
            ) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final List<CatalogItem> frames =
                  snapshot.data ?? const <CatalogItem>[];
              if (frames.isEmpty) {
                return const EmptyState(
                  icon: Icons.search_off,
                  title: 'مفيش موديل بالاسم ده',
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: frames.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (BuildContext context, int index) {
                  final CatalogItem frame = frames[index];
                  return SurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    onTap: () => Navigator.of(context).pop(frame),
                    child: Row(
                      children: <Widget>[
                        CircleAvatar(
                          backgroundColor: scheme.primary.withOpacity(0.1),
                          child: Icon(
                            Icons.visibility,
                            color: scheme.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                frame.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${frame.subtitle} · ${frame.code}',
                                style: TextStyle(
                                  color: scheme.outline,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                frame.quantity > 0
                                    ? 'متاح ${frame.quantity}'
                                    : 'خلص من المخزن',
                                style: TextStyle(
                                  color: frame.quantity > 0
                                      ? scheme.outline
                                      : scheme.error,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          Fmt.money(frame.salePrice),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
