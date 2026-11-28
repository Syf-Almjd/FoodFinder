import 'package:flutter/material.dart';

import '../../../config/themes/pal.dart';
import '../../../data/local/stores.dart';
import '../../../domain/shopping_list.dart';
import '../../Shared/ui.dart';

class ShoppingPage extends StatelessWidget {
  const ShoppingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return SafeArea(
      bottom: false,
      child: ValueListenableBuilder<List<ShoppingItem>>(
        valueListenable: ShoppingStore.items,
        builder: (context, items, _) {
          final left = items.where((e) => !e.done).length;
          final groups = <String, List<ShoppingItem>>{};
          for (final it in items) {
            groups.putIfAbsent(it.meal, () => []).add(it);
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: ScreenTitle(
                    kicker: '$left of ${items.length} left',
                    first: 'Shopping',
                    second: 'list'),
              ),
              Expanded(
                child: items.isEmpty
                    ? const EmptyState(
                        icon: Icons.shopping_basket_outlined,
                        title: 'Your list is empty',
                        hint:
                            'Open a meal and tap "Add all to list" to collect its ingredients.')
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                        children: [
                          for (final e in groups.entries) ...[
                            Padding(
                              padding: const EdgeInsets.only(top: 12, bottom: 8),
                              child: Text(e.key.toUpperCase(),
                                  style: TextStyle(
                                      fontSize: 14,
                                      letterSpacing: 0.8,
                                      fontWeight: FontWeight.w700,
                                      color: p.muted)),
                            ),
                            for (final it in e.value) _Row(item: it),
                          ],
                          if (items.any((e) => e.done))
                            Center(
                              child: TextButton(
                                style: TextButton.styleFrom(
                                    minimumSize: const Size(48, 48),
                                    foregroundColor: p.accent),
                                onPressed: ShoppingStore.clearDone,
                                child: const Text('Clear checked items',
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final ShoppingItem item;
  const _Row({required this.item});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey('shop_${item.key}'),
        direction: DismissDirection.endToStart,
        background: Container(
            decoration: BoxDecoration(
                color: p.line, borderRadius: BorderRadius.circular(16))),
        onDismissed: (_) => ShoppingStore.remove(item),
        child: Material(
          color: p.card,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: p.line)),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => ShoppingStore.toggle(item),
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: item.done ? p.accent : Colors.transparent,
                      border: Border.all(
                          color: item.done ? p.accent : p.muted, width: 1.6)),
                  child: item.done
                      ? Icon(Icons.check_rounded, size: 18, color: p.onAccent)
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(item.name,
                      style: TextStyle(
                          fontSize: 16,
                          color: item.done ? p.muted : p.text,
                          decoration:
                              item.done ? TextDecoration.lineThrough : null)),
                ),
                const SizedBox(width: 8),
                Text(item.measure,
                    style: TextStyle(fontSize: 15, color: p.muted)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
