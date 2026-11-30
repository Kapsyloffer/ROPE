import 'package:flutter/material.dart';

import 'modals/credits_dialog.dart';

class CreditsSettingsCard extends StatelessWidget {
  final VoidCallback onUpdate;

  const CreditsSettingsCard({super.key, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: () => showDialog(
          context: context,
          builder: (_) => CreditsDialog(onUpdate: onUpdate),
        ),
        child: const Text(
          'Made in Sweden 🇸🇪🇸🇪🇸🇪',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
