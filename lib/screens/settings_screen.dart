import 'package:flutter/material.dart';

import '../logic/money.dart';
import '../services/settings_store.dart';

/// Tithe percentage and default WhatsApp number.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.settings});

  final SettingsStore settings;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: widget.settings.defaultPhone);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _savePhone() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final text = _phoneController.text.trim();
    final normalized = text.isEmpty ? '' : normalizeKenyanPhone(text)!;
    final messenger = ScaffoldMessenger.of(context);
    await widget.settings.setDefaultPhone(normalized);
    _phoneController.text = normalized.isEmpty ? '' : '+$normalized';
    messenger.showSnackBar(
      SnackBar(content: Text(normalized.isEmpty ? 'Default number cleared' : 'Default number saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final percent = widget.settings.tithePercent;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Tithe percentage',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 4),
            const Text(
              'Most people give 10%. Change it if your church or your own commitment is different.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    key: const Key('percentSlider'),
                    value: percent,
                    min: SettingsStore.minPercent,
                    max: 30,
                    divisions: 58,
                    label: '${formatPercent(percent)}%',
                    onChanged: (v) => widget.settings.setTithePercent((v * 2).round() / 2),
                  ),
                ),
                SizedBox(
                  width: 64,
                  child: Text(
                    '${formatPercent(percent)}%',
                    key: const Key('percentLabel'),
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            if (percent != defaultTithePercent)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => widget.settings.setTithePercent(defaultTithePercent),
                  child: const Text('Reset to 10%'),
                ),
              ),
            const Divider(height: 40),
            const Text(
              'Default WhatsApp number',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pre-filled on the calculator so you do not have to type it each time.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: TextFormField(
                key: const Key('defaultPhoneField'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile number',
                  hintText: '0712 345 678',
                  prefixIcon: Icon(Icons.phone, color: Colors.green),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return null;
                  return normalizeKenyanPhone(text) == null
                      ? 'Enter a Kenyan mobile number, e.g. 0712 345 678'
                      : null;
                },
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton(
                key: const Key('savePhoneButton'),
                onPressed: _savePhone,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
                child: const Text('Save number'),
              ),
            ),
            const Divider(height: 40),
            const Text(
              'About',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tithe Easy keeps everything on this device. Nothing is uploaded; WhatsApp only opens '
              'when you tap "Send on WhatsApp".',
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
