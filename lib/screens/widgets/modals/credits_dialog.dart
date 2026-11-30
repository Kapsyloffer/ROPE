import 'package:flutter/material.dart';

import '../reset_settings_button.dart';

class CreditsDialog extends StatelessWidget {
  final VoidCallback onUpdate;

  const CreditsDialog({super.key, required this.onUpdate});

  static const List<(String, String, String)> _credits = [
    (
      'RPG Awesome',
      'Daniela Howe & Ivan Montiel',
      'Font: SIL OFL 1.1',
    ),
    (
      'Game-icons.net',
      'Lorc, Delapouite & contributors',
      'Artwork behind RPG Awesome: CC BY 3.0',
    ),
    (
      'Font Awesome 5 Free',
      'Fonticons, Inc.',
      'Icons: CC BY 4.0 · Font: SIL OFL 1.1',
    ),
    (
      'Material Icons',
      'Google',
      'Apache License 2.0',
    ),
    (
      'fluttericon',
      'rbcprolabs',
      'MIT License',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 640),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 8, 8),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Credits', style: theme.textTheme.titleLarge),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final (name, author, license) in _credits)
                    ListTile(
                      dense: true,
                      title: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('$author\n$license'),
                      isThreeLine: true,
                    ),
                  const Divider(height: 32),
                  ResetSettingsButton(
                    onUpdate: () {
                      onUpdate();
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
