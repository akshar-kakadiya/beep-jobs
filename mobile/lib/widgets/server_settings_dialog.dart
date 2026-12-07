import 'package:flutter/material.dart';

import '../core/config/api_config.dart';
import '../core/theme/app_theme.dart';

/// Dialog allowing users to configure the backend API base URL at runtime.
class ServerSettingsDialog extends StatefulWidget {
  const ServerSettingsDialog({
    super.key,
    required this.currentBaseUrl,
  });

  final String currentBaseUrl;

  static Future<String?> show(
    BuildContext context, {
    required String currentBaseUrl,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => ServerSettingsDialog(currentBaseUrl: currentBaseUrl),
    );
  }

  @override
  State<ServerSettingsDialog> createState() => _ServerSettingsDialogState();
}

class _ServerSettingsDialogState extends State<ServerSettingsDialog> {
  late final TextEditingController _controller;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentBaseUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectPreset(String url) {
    _controller.text = url;
    setState(() => _validationError = null);
  }

  void _apply() {
    final candidate = _controller.text.trim();
    if (!ApiConfig.isValidBaseUrl(candidate)) {
      setState(() {
        _validationError = 'Enter a valid http:// or https:// URL';
      });
      return;
    }
    Navigator.of(context).pop(ApiConfig.normalizeBaseUrl(candidate));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('API Base URL'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Connect to `python -m jobfeed.server` (listens on 0.0.0.0:8000):',
              style: TextStyle(fontSize: 13, color: AppTheme.inkSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: 'Server URL',
                hintText: ApiConfig.androidEmulatorBaseUrl,
                errorText: _validationError,
              ),
              onChanged: (_) {
                if (_validationError != null) {
                  setState(() => _validationError = null);
                }
              },
              onSubmitted: (_) => _apply(),
            ),
            const SizedBox(height: 12),
            const Text(
              'Quick presets:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.inkMuted,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ActionChip(
                  label: const Text('Android Emulator'),
                  onPressed: () =>
                      _selectPreset(ApiConfig.androidEmulatorBaseUrl),
                ),
                ActionChip(
                  label: const Text('Web / Localhost'),
                  onPressed: () => _selectPreset(ApiConfig.localhostBaseUrl),
                ),
                ActionChip(
                  label: const Text('Physical Device (LAN)'),
                  onPressed: () => _selectPreset(ApiConfig.lanExampleBaseUrl),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Tip: For a physical phone on Wi-Fi, replace 192.168.1.100 with your computer’s LAN IP.',
              style: TextStyle(fontSize: 12, color: AppTheme.inkMuted),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _apply,
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryIndigo,
          ),
          child: const Text('Save & Reload'),
        ),
      ],
    );
  }
}
