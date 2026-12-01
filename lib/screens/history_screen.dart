import 'package:flutter/material.dart';

import '../logic/money.dart';
import '../models/contribution.dart';
import '../models/purpose.dart';
import '../services/history_store.dart';

/// Saved transactions, newest first, with monthly and all-time totals.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.store});

  final HistoryStore store;

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('This deletes every saved transaction on this device. It cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Clear')),
        ],
      ),
    );
    if (ok ?? false) await store.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (!store.isLoaded) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = store.items;
        if (items.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 56, color: Colors.black26),
                  SizedBox(height: 12),
                  Text('Nothing saved yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  SizedBox(height: 4),
                  Text(
                    'Saved tithes, budgets and contributions show up here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
          );
        }

        final now = DateTime.now();
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(child: _StatCard(label: 'Given this month', value: store.givenInMonth(now))),
                    const SizedBox(width: 12),
                    Expanded(child: _StatCard(label: 'All-time tithe', value: store.totalTithe)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text('${items.length} saved', style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _confirmClear(context),
                      icon: const Icon(Icons.delete_sweep_outlined),
                      label: const Text('Clear all'),
                    ),
                  ],
                ),
                const Text('Swipe an entry to delete it.', style: TextStyle(color: Colors.black45, fontSize: 13)),
                const SizedBox(height: 8),
                for (final item in items)
                  Dismissible(
                    key: ValueKey(item.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      color: Colors.red.shade100,
                      child: const Icon(Icons.delete, color: Colors.red),
                    ),
                    onDismissed: (_) => store.remove(item.id),
                    child: _HistoryTile(item: item),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        color: Colors.green.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 6),
              Text(
                formatKsh(value),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
              ),
            ],
          ),
        ),
      );
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.item});

  final Contribution item;

  @override
  Widget build(BuildContext context) {
    final subtitle = <String>[
      formatDate(item.date),
      if (item.purpose != Purpose.other) 'from ${formatKsh(item.amount)}',
      if (item.note != null) item.note!,
    ].join(' · ');

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Icon(item.purpose.icon, color: Colors.green),
        ),
        title: Text(item.purpose.label),
        subtitle: Text(subtitle),
        trailing: Text(formatKsh(item.given), style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
