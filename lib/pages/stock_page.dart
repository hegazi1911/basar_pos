import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../format.dart';

/// Read-only stock list (frames, lenses, accessories).
///
/// Editing stock is a supervisor action in the policies; this first version
/// only reads.
class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  late Future<List<dynamic>> _items;

  @override
  void initState() {
    super.initState();
    _items = _fetchItems();
  }

  Future<List<dynamic>> _fetchItems() {
    return Supabase.instance.client
        .from('stock_items')
        .select('id, code, name, kind, category, quantity, sale_price')
        .order('name')
        .limit(500);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _items,
      builder: (
        BuildContext context,
        AsyncSnapshot<List<dynamic>> snapshot,
      ) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Could not load stock: ${snapshot.error}'),
            ),
          );
        }

        final List<dynamic> items = snapshot.data ?? <dynamic>[];
        if (items.isEmpty) {
          return const Center(child: Text('No stock items yet'));
        }

        return RefreshIndicator(
          onRefresh: () async {
            setState(() => _items = _fetchItems());
          },
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (BuildContext context, int index) {
              final dynamic item = items[index];
              final int quantity =
                  item['quantity'] is int ? item['quantity'] as int : 0;
              return ListTile(
                leading: CircleAvatar(
                  child: Text(
                    quantity.toString(),
                    style: TextStyle(
                      fontSize: 12,
                      color: quantity == 0
                          ? Theme.of(context).colorScheme.error
                          : null,
                    ),
                  ),
                ),
                title: Text('${item['name'] ?? ''} (${item['code'] ?? ''})'),
                subtitle: Text(
                  '${Format.label(item['kind'])} - '
                  '${Format.label(item['category'])}',
                ),
                trailing: Text(Format.money(item['sale_price'])),
              );
            },
          ),
        );
      },
    );
  }
}
