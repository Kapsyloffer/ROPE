import 'package:flutter/material.dart';

import '../../models/settings.dart';

class MiscellaneousSettingsCard extends StatelessWidget {
  final VoidCallback onUpdate;

  const MiscellaneousSettingsCard({super.key, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  const Icon(Icons.build),
                  const SizedBox(width: 8),
                  Text(
                    'Miscellaneous',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const Divider(),
            SwitchListTile(
              secondary: const Icon(Icons.shield_sharp),
              title: const Text('Use Commander Damage'),
              value: Settings.useCommanderDamage,
              onChanged: (value) {
                Settings.useCommanderDamage = value;
                Settings.save();
                onUpdate();
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.view_week_outlined),
              title: const Text('Show Commander Damage Row'),
              value: Settings.showCommanderDamageRow,
              onChanged: Settings.useCommanderDamage
                  ? (value) {
                      Settings.showCommanderDamageRow = value;
                      Settings.save();
                      onUpdate();
                    }
                  : null,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.casino),
              title: const Text('Use Counters'),
              value: Settings.useCounters,
              onChanged: (value) {
                Settings.useCounters = value;
                Settings.save();
                onUpdate();
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.more_horiz),
              title: const Text('Show Counter Row'),
              value: Settings.showCounterRow,
              onChanged: Settings.useCounters
                  ? (value) {
                      Settings.showCounterRow = value;
                      Settings.save();
                      onUpdate();
                    }
                  : null,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.tune),
              title: const Text('Custom counters'),
              value: Settings.useCustomCounters,
              onChanged: Settings.useCounters
                  ? (value) {
                      Settings.useCustomCounters = value;
                      Settings.save();
                      onUpdate();
                    }
                  : null,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.unfold_more),
              title: const Text('Show Swipe Indicators'),
              value: Settings.showSwipePills,
              onChanged: (Settings.useCounters || Settings.useCommanderDamage)
                  ? (value) {
                      Settings.showSwipePills = value;
                      Settings.save();
                      onUpdate();
                    }
                  : null,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.hourglass_empty),
              title: const Text('Timer hitbox covers screen (Experimental)'),
              value: Settings.passOnCenter,
              onChanged: (value) {
                Settings.passOnCenter = value;
                Settings.save();
                onUpdate();
              },
            ),
          ],
        ),
      ),
    );
  }
}
