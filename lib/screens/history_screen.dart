import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../logic/export.dart';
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

  Future<void> _copyCsv(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: contributionsToCsv(store.items)));
    messenger.showSnackBar(
      const SnackBar(content: Text('History copied as CSV — paste it into Excel or Google Sheets')),
    );
  }

  void _delete(BuildContext context, Contribution item) {
    final messenger = ScaffoldMessenger.of(context);
    store.remove(item.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.purpose.label} entry deleted'),
          action: SnackBarAction(label: 'Undo', onPressed: () => store.restore(item)),
        ),
      );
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
                const SizedBox(height: 12),
                _MonthlyChart(
                  months: monthlyTotals(items.map((c) => (c.date, c.given)), now),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text('${items.length} saved', style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    IconButton(
                      key: const Key('copyCsvButton'),
                      tooltip: 'Copy as CSV',
                      onPressed: () => _copyCsv(context),
                      icon: const Icon(Icons.copy_all_outlined),
                    ),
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
                    onDismissed: (_) => _delete(context, item),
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

/// Bar chart of the amount given in each of the last six months.
class _MonthlyChart extends StatelessWidget {
  const _MonthlyChart({required this.months});

  final List<MonthTotal> months;

  @override
  Widget build(BuildContext context) {
    final max = months.fold(0.0, (m, t) => t.total > m ? t.total : m);
    const barArea = 110.0;
    return Card(
      elevation: 0,
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Given per month', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 12),
            SizedBox(
              height: barArea + 56,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final m in months)
                    Expanded(
                      child: Tooltip(
                        message: '${m.label} ${m.year}: ${formatKsh(m.total)}',
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              m.total == 0 ? '' : _compact(m.total),
                              style: const TextStyle(fontSize: 11, color: Colors.black54),
                            ),
                            const SizedBox(height: 4),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOut,
                              height: max == 0 ? 2 : 2 + (m.total / max) * barArea,
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: m.total == 0 ? Colors.green.shade100 : Colors.green,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(m.label, style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 1500 -> "1.5k", 2500000 -> "2.5M".
  static String _compact(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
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
