import 'package:flutter/material.dart';
import 'package:fluttericon/font_awesome5_icons.dart';

import '../../helpers/counter_icons.dart';
import '../../models/counters.dart';
import '../../models/settings.dart';
import 'modals/counter_edit_dialog.dart';

class CounterSettingsCard extends StatefulWidget {
  final VoidCallback? onUpdate;

  const CounterSettingsCard({super.key, this.onUpdate});

  @override
  State<CounterSettingsCard> createState() => _CounterSettingsCardState();
}

class _CounterSettingsCardState extends State<CounterSettingsCard> {
  static const List<int> _pageSecondOptions = [2, 3, 4, 5, 8, 10];

  void _save() {
    Settings.save();
    widget.onUpdate?.call();
  }

  void _onReorder(int oldIndex, int newIndex) {
    final library = Settings.customCounterDefinitions;
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      library.insert(newIndex, library.removeAt(oldIndex));
    });
    _save();
  }

  void _setDefault(int index, bool value) {
    final library = Settings.customCounterDefinitions;
    setState(() {
      library[index] = library[index].copyWith(isDefault: value);
    });
    _save();
  }

  Future<void> _openEditor({CounterDefinition? existing}) async {
    final result = await showDialog<CounterEditResult>(
      context: context,
      builder: (_) => CounterEditDialog(
        existing: existing,
        library: Settings.customCounterDefinitions,
      ),
    );
    if (!mounted || result == null) return;

    final library = Settings.customCounterDefinitions;
    setState(() {
      final saved = result.definition;
      if (saved == null) {
        library.removeWhere((d) => d.id == existing?.id);
      } else {
        final index = library.indexWhere((d) => d.id == saved.id);
        if (index >= 0) {
          library[index] = saved;
        } else {
          library.add(saved);
        }
      }
    });
    _save();
  }

  String _subtitle(CounterDefinition def) => switch (def.type) {
    CounterType.lethal => 'Lethal at ${def.lethalAmount}',
    CounterType.toggle when def.exclusive => 'Toggle · one player at a time',
    _ => def.type.label,
  };

  Widget _buildPageTimeTile() {
    final List<int> options = {
      ..._pageSecondOptions,
      Settings.counterPageSeconds,
    }.toList()..sort();

    return ListTile(
      leading: const Icon(Icons.timer_outlined),
      title: const Text('Counter page time'),
      trailing: DropdownButton<int>(
        value: Settings.counterPageSeconds,
        underline: const SizedBox(),
        items: [
          for (final seconds in options)
            DropdownMenuItem(value: seconds, child: Text('${seconds}s')),
        ],
        onChanged: (value) {
          if (value == null) return;
          setState(() => Settings.counterPageSeconds = value);
          _save();
        },
      ),
    );
  }

  Widget _buildLibrary() {
    final List<CounterDefinition> library = Settings.customCounterDefinitions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: library.length,
          onReorder: _onReorder,
          itemBuilder: (context, index) {
            final def = library[index];
            return ListTile(
              key: ValueKey(def.id),
              contentPadding: const EdgeInsets.only(left: 0, right: 4),
              leading: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ReorderableDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.drag_handle),
                    ),
                  ),
                  SizedBox(
                    width: 32,
                    child: Center(child: CounterIcon(def.icon, size: 24)),
                  ),
                ],
              ),
              title: Text(def.name),
              subtitle: Text(_subtitle(def)),
              trailing: Tooltip(
                message: 'Add to new games',
                child: Checkbox(
                  value: def.isDefault,
                  onChanged: (value) => _setDefault(index, value ?? false),
                ),
              ),
              onTap: () => _openEditor(existing: def),
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
          child: Tooltip(
            message: 'Add counter',
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _openEditor(),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool countersOn = Settings.useCounters;
    final bool libraryEnabled = countersOn && Settings.useCustomCounters;

    return Opacity(
      opacity: countersOn ? 1.0 : 0.5,
      child: IgnorePointer(
        ignoring: !countersOn,
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 24,
                        child: Icon(FontAwesome5.dice_d20, size: 20),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Counters',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                _buildPageTimeTile(),
                const Divider(),
                Opacity(
                  opacity: libraryEnabled ? 1.0 : 0.5,
                  child: IgnorePointer(
                    ignoring: !libraryEnabled,
                    child: _buildLibrary(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
