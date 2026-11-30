import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../helpers/counter_icons.dart';
import '../../../models/counters.dart';

class CounterEditResult {
  final CounterDefinition? definition;

  const CounterEditResult.save(CounterDefinition this.definition);
  const CounterEditResult.delete() : definition = null;
}

class CounterEditDialog extends StatefulWidget {
  final CounterDefinition? existing;
  final List<CounterDefinition> library;

  const CounterEditDialog({super.key, this.existing, required this.library});

  @override
  State<CounterEditDialog> createState() => _CounterEditDialogState();
}

class _CounterEditDialogState extends State<CounterEditDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _lethalController;
  late final List<CounterDefinition> _missingPresets;
  late CounterType _type;
  late String _icon;
  late bool _exclusive;

  String _presetId = '';
  bool _iconsOpen = false;
  String? _nameError;
  String? _lethalError;

  bool get _isNew => widget.existing == null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _lethalController = TextEditingController(
      text: '${existing?.lethalAmount ?? 10}',
    );
    _type = existing?.type ?? CounterType.standard;
    _icon = existing?.icon ?? 'plus_one';
    _exclusive = existing?.exclusive ?? false;

    final usedIds = widget.library.map((d) => d.id).toSet();
    _missingPresets = CounterDefinition.presets()
        .where((p) => !usedIds.contains(p.id))
        .toList();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lethalController.dispose();
    super.dispose();
  }

  void _applyPreset(String id) {
    setState(() {
      _presetId = id;
      if (id.isEmpty) return;
      final preset = _missingPresets.firstWhere((p) => p.id == id);
      _nameController.text = preset.name;
      _lethalController.text = '${preset.lethalAmount}';
      _type = preset.type;
      _icon = preset.icon;
      _exclusive = preset.exclusive;
      _nameError = null;
      _lethalError = null;
    });
  }

  void _save() {
    final name = _nameController.text.trim();
    final lethal = int.tryParse(_lethalController.text.trim());

    setState(() {
      _nameError = name.isEmpty ? 'Give the counter a name' : null;
      _lethalError =
          _type == CounterType.lethal && (lethal == null || lethal < 1)
          ? 'Enter a number above 0'
          : null;
    });
    if (_nameError != null || _lethalError != null) return;

    final definition = CounterDefinition(
      id:
          widget.existing?.id ??
          (_presetId.isNotEmpty ? _presetId : CounterDefinition.newId()),
      name: name,
      type: _type,
      icon: _icon,
      lethalAmount: lethal ?? widget.existing?.lethalAmount ?? 10,
      exclusive: _type == CounterType.toggle && _exclusive,
      isDefault: widget.existing?.isDefault ?? false,
    );
    Navigator.of(context).pop(CounterEditResult.save(definition));
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete counter?'),
        content: Text(
          '${widget.existing!.name} will be removed from all players.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pop(const CounterEditResult.delete());
    }
  }

  Widget _dropdownField<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          isExpanded: true,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _iconLabel(Widget icon, String label) {
    return Row(
      children: [
        SizedBox(width: 24, child: Center(child: icon)),
        const SizedBox(width: 12),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
  }

  Widget _iconField(ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: () => setState(() => _iconsOpen = !_iconsOpen),
          child: InputDecorator(
            isFocused: _iconsOpen,
            decoration: const InputDecoration(
              labelText: 'Icon',
              border: OutlineInputBorder(),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  child: Center(child: CounterIcon(_icon, size: 22)),
                ),
                const Spacer(),
                Icon(_iconsOpen ? Icons.arrow_drop_up : Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: _iconsOpen
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in CounterIcons.all)
                        _iconTile(option, scheme),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _iconTile(CounterIconOption option, ColorScheme scheme) {
    final bool selected = option.key == _icon;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => setState(() {
        _icon = option.key;
        _iconsOpen = false;
      }),
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer : null,
          border: Border.all(
            color: selected ? scheme.primary : Colors.grey.shade400,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: CounterIcon(option.key, size: 24),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(_isNew ? 'New Counter' : 'Edit Counter'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isNew && _missingPresets.isNotEmpty) ...[
                _dropdownField<String>(
                  label: 'Preset',
                  value: _presetId,
                  items: [
                    DropdownMenuItem(
                      value: '',
                      child: _iconLabel(
                        const Icon(Icons.edit_outlined, size: 20),
                        'Custom',
                      ),
                    ),
                    for (final preset in _missingPresets)
                      DropdownMenuItem(
                        value: preset.id,
                        child: _iconLabel(
                          CounterIcon(preset.icon, size: 18),
                          preset.name,
                        ),
                      ),
                  ],
                  onChanged: (value) => _applyPreset(value ?? ''),
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Name',
                  border: const OutlineInputBorder(),
                  errorText: _nameError,
                ),
              ),
              const SizedBox(height: 16),
              _dropdownField<CounterType>(
                label: 'Type',
                value: _type,
                items: [
                  for (final type in CounterType.values)
                    DropdownMenuItem(value: type, child: Text(type.label)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _type = value);
                },
              ),
              if (_type == CounterType.lethal) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: _lethalController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: 'Lethal at',
                    border: const OutlineInputBorder(),
                    errorText: _lethalError,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              _iconField(scheme),
              if (_type == CounterType.toggle) ...[
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('One player at a time'),
                  value: _exclusive,
                  onChanged: (value) => setState(() => _exclusive = value),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (!_isNew)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: _confirmDelete,
            child: const Text('Delete'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
