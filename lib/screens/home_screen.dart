import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../logic/money.dart';
import '../models/contribution.dart';
import '../models/purpose.dart';
import '../services/history_store.dart';
import '../services/settings_store.dart';

/// Pick a purpose, enter an amount, see the breakdown, save it and
/// optionally send the summary on WhatsApp.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store, required this.settings, this.onSaved});

  final HistoryStore store;
  final SettingsStore settings;

  /// Called after a transaction is saved and the summary is closed.
  final VoidCallback? onSaved;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _phoneController = TextEditingController();
  final _noteController = TextEditingController();

  Purpose _purpose = Purpose.tithe;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _phoneController.text = widget.settings.defaultPhone;
  }

  double get _percent => widget.settings.tithePercent;

  @override
  void dispose() {
    _amountController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double? get _amount => parseAmount(_amountController.text);

  String get _amountLabel => switch (_purpose) {
        Purpose.tithe => 'Income earned',
        Purpose.budget => 'Budget amount',
        Purpose.other => 'Contribution amount',
      };

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = _amount!;
    final phoneText = _phoneController.text.trim();
    final phone = phoneText.isEmpty ? null : normalizeKenyanPhone(phoneText);
    final note = _noteController.text.trim();

    final contribution = Contribution(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      purpose: _purpose,
      amount: amount,
      tithe: _purpose == Purpose.other ? null : titheOf(amount, percent: _percent),
      tithePercent: _purpose == Purpose.other ? null : _percent,
      date: DateTime.now(),
      phone: phone,
      note: note.isEmpty ? null : note,
    );

    setState(() => _saving = true);
    await widget.store.add(contribution);
    if (!mounted) return;
    setState(() => _saving = false);

    await showDialog<void>(
      context: context,
      builder: (context) => _SummaryDialog(contribution: contribution),
    );
    if (!mounted) return;

    _amountController.clear();
    _noteController.clear();
    if (_phoneController.text.trim().isEmpty) _phoneController.text = widget.settings.defaultPhone;
    setState(() {});
    widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final amount = _amount;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.green.shade50, Colors.white],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Text(
                    'Easy Tithe & Contribution Manager',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Work out your tithe, plan a budget and keep a record of what you give.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.black54),
                  ),
                  const SizedBox(height: 28),
                  const _SectionTitle('What is this for?'),
                  const SizedBox(height: 12),
                  SegmentedButton<Purpose>(
                    segments: [
                      for (final p in Purpose.values)
                        ButtonSegment(value: p, label: Text(p.label), icon: Icon(p.icon)),
                    ],
                    selected: {_purpose},
                    onSelectionChanged: (selection) => setState(() => _purpose = selection.first),
                  ),
                  const SizedBox(height: 24),
                  _SectionTitle(_amountLabel),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('amountField'),
                    controller: _amountController,
                    decoration: InputDecoration(
                      labelText: _amountLabel,
                      prefixText: 'KSH ',
                      prefixIcon: Icon(_purpose.icon, color: Colors.green),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    validator: (value) =>
                        parseAmount(value) == null ? 'Enter an amount greater than 0' : null,
                  ),
                  const SizedBox(height: 16),
                  if (amount != null) _Breakdown(purpose: _purpose, amount: amount, percent: _percent),
                  const SizedBox(height: 24),
                  const _SectionTitle('Mobile number (optional)'),
                  const SizedBox(height: 4),
                  const Text(
                    'Used to send the summary on WhatsApp.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('phoneField'),
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Mobile number',
                      hintText: '0712 345 678',
                      prefixIcon: Icon(Icons.phone, color: Colors.green),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return null;
                      return normalizeKenyanPhone(text) == null
                          ? 'Enter a Kenyan mobile number, e.g. 0712 345 678'
                          : null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                      hintText: 'e.g. December salary',
                      prefixIcon: Icon(Icons.edit_note, color: Colors.green),
                    ),
                    maxLength: 80,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    key: const Key('saveButton'),
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                          )
                        : const Text('Save', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Everything is stored only on this device.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.black45),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
      );
}

/// Live result card under the amount field.
class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.purpose, required this.amount, required this.percent});

  final Purpose purpose;
  final double amount;
  final double percent;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, double)>[];
    switch (purpose) {
      case Purpose.tithe:
        final tithe = titheOf(amount, percent: percent);
        rows.add(('Tithe (${formatPercent(percent)}%)', tithe));
        rows.add(('Remaining', amount - tithe));
      case Purpose.budget:
        final split = splitBudget(amount, tithePercent: percent);
        rows.add(('Tithe (${formatPercent(percent)}%)', split.tithe));
        rows.add(('Needs (50% of the rest)', split.needs));
        rows.add(('Wants (30% of the rest)', split.wants));
        rows.add(('Savings (20% of the rest)', split.savings));
      case Purpose.other:
        rows.add(('Contribution', amount));
    }

    return Card(
      elevation: 0,
      color: Colors.green.shade100,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (final (label, value) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
                    Text(
                      formatKsh(value),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shown after saving: the report, with a real WhatsApp hand-off.
class _SummaryDialog extends StatelessWidget {
  const _SummaryDialog({required this.contribution});

  final Contribution contribution;

  String get _report {
    final c = contribution;
    final lines = <String>[
      'Tithe Easy — ${c.purpose.label}',
      'Date: ${formatDate(c.date)}',
    ];
    final percent = c.tithePercent ?? defaultTithePercent;
    final pctLabel = '${formatPercent(percent)}%';
    switch (c.purpose) {
      case Purpose.tithe:
        lines.add('Income: ${formatKsh(c.amount)}');
        lines.add('Tithe ($pctLabel): ${formatKsh(c.tithe ?? 0)}');
      case Purpose.budget:
        final split = splitBudget(c.amount, tithePercent: percent);
        lines.add('Budget: ${formatKsh(c.amount)}');
        lines.add('Tithe ($pctLabel): ${formatKsh(split.tithe)}');
        lines.add('Needs: ${formatKsh(split.needs)}');
        lines.add('Wants: ${formatKsh(split.wants)}');
        lines.add('Savings: ${formatKsh(split.savings)}');
      case Purpose.other:
        lines.add('Contribution: ${formatKsh(c.amount)}');
    }
    if (c.note != null) lines.add('Note: ${c.note}');
    return lines.join('\n');
  }

  Future<void> _sendOnWhatsApp(BuildContext context) async {
    final uri = Uri.https('wa.me', '/${contribution.phone}', {'text': _report});
    final messenger = ScaffoldMessenger.of(context);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not open WhatsApp on this device.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Saved'),
      content: SingleChildScrollView(child: Text(_report)),
      actions: [
        if (contribution.phone != null)
          TextButton.icon(
            onPressed: () => _sendOnWhatsApp(context),
            icon: const Icon(Icons.send),
            label: const Text('Send on WhatsApp'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
