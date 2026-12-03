import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/player.dart';
import '../models/settings.dart';
import '../models/counters.dart';
import '../helpers/outlined_text.dart';
import '../helpers/outlined_icon.dart';
import '../helpers/counter_icons.dart';

class CountersGrid extends StatefulWidget {
  final Player player;
  final void Function(String, int) onCounterAdjust;
  final bool isVisible;
  final double topMargin;

  const CountersGrid({
    super.key,
    required this.player,
    required this.onCounterAdjust,
    required this.isVisible,
    this.topMargin = 0.0,
  });

  @override
  State<CountersGrid> createState() => _CountersGridState();
}

class _CountersGridState extends State<CountersGrid> {
  bool _isPicking = false;

  String? _editingKey;

  @override
  void didUpdateWidget(covariant CountersGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.isVisible && !widget.isVisible) ||
        oldWidget.player != widget.player) {
      _isPicking = false;
      _editingKey = null;
    }
  }

  int get _order => widget.player.order;
  bool get _useOutline => Settings.playerUseOutline[_order];
  Color get _outlineColor => Settings.playerOutlineColors[_order];
  Color get _textColor =>
      widget.player.alive ? Settings.playerTextColors[_order] : Colors.red;
  Color get _inactiveColor => widget.player.alive
      ? Settings.playerTextColors[_order].withValues(alpha: 0.4)
      : Colors.red.shade900;
  Color get _borderColor => widget.player.alive
      ? Settings.playerTextColors[_order].withValues(alpha: 0.3)
      : Colors.red.shade900;

  void _startEditing(String key) {
    HapticFeedback.mediumImpact();
    setState(() => _editingKey = key);
  }

  void _stopEditing() {
    setState(() => _editingKey = null);
  }

  Widget _counterIcon(CounterDefinition def, double size, {Color? color}) {
    return CounterIcon(
      def.icon,
      size: size,
      color: color ?? _textColor,
      useOutline: _useOutline,
      outlineColor: _outlineColor,
      strokeWidth: 3.0,
    );
  }

  Widget _buildCounterAdjustButton(
    IconData icon,
    VoidCallback onTap,
    Color color,
  ) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: OutlinedIcon(
                icon,
                size: 28,
                color: color,
                useOutline: _useOutline,
                outlineColor: _outlineColor,
                strokeWidth: 2.0,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCounterData({
    required String editKey,
    required Widget prefixWidget,
    required int value,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
  }) {
    final bool isEditing = _editingKey == editKey;
    final Widget number = OutlinedText(
      '$value',
      style: TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.bold,
        color: _textColor,
      ),
      useOutline: _useOutline,
      outlineColor: _outlineColor,
      strokeWidth: 4.0,
    );

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isEditing
            ? _stopEditing
            : () {
                HapticFeedback.selectionClick();
                setState(() => _editingKey = null);
                onIncrement();
              },
        onLongPress: isEditing ? null : () => _startEditing(editKey),
        child: Container(
          color: Colors.transparent,
          child: isEditing
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildCounterAdjustButton(Icons.remove, () {
                      HapticFeedback.selectionClick();
                      setState(() {});
                      onDecrement();
                    }, _textColor),
                    Expanded(
                      flex: 2,
                      child: Center(
                        child: FittedBox(fit: BoxFit.scaleDown, child: number),
                      ),
                    ),
                    _buildCounterAdjustButton(Icons.add, () {
                      HapticFeedback.selectionClick();
                      setState(() {});
                      onIncrement();
                    }, _textColor),
                  ],
                )
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          prefixWidget,
                          const SizedBox(width: 8),
                          number,
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildToggleDisplay({
    required Widget prefixWidget,
    required bool isEnabled,
    required VoidCallback onToggle,
  }) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          setState(() {});
          onToggle();
        },
        child: Container(
          color: Colors.transparent,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    prefixWidget,
                    const SizedBox(width: 8),
                    OutlinedIcon(
                      isEnabled ? Icons.check : Icons.close,
                      size: 40,
                      color: isEnabled ? _textColor : _inactiveColor,
                      useOutline: _useOutline,
                      outlineColor: _outlineColor,
                      strokeWidth: 3.0,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCounterCell(List<Widget> children) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4.0),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: _borderColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }

  Widget _buildActionCell({
    required IconData icon,
    String? label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: _borderColor),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(8.0),
            onTap: onTap,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedIcon(
                      icon,
                      size: 36,
                      color: _textColor,
                      useOutline: _useOutline,
                      outlineColor: _outlineColor,
                      strokeWidth: 3.0,
                    ),
                    if (label != null) ...[
                      const SizedBox(width: 8),
                      OutlinedText(
                        label,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: _textColor,
                        ),
                        useOutline: _useOutline,
                        outlineColor: _outlineColor,
                        strokeWidth: 3.0,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _adjustPair(String id, PairCounter counter, int index, int amount) {
    final int next = counter.amounts[index] + amount;
    if (next < 0) return;
    counter.amounts[index] = next;
    widget.onCounterAdjust(id, 0);
  }

  Widget _buildCounter(CounterDefinition def, Counter counter) {
    if (counter is ToggleCounter) {
      return _buildCounterCell([
        _buildToggleDisplay(
          prefixWidget: _counterIcon(def, 36),
          isEnabled: counter.enabled,
          onToggle: () => widget.onCounterAdjust(def.id, 1),
        ),
      ]);
    }

    if (counter is PairCounter) {
      final bool hasPartner = Settings.hasPartner[_order];
      return _buildCounterCell([
        for (int i = 0; i < (hasPartner ? 2 : 1); i++)
          _buildCounterData(
            editKey: '${def.id}#$i',
            prefixWidget: _counterIcon(def, 36),
            value: counter.amounts[i],
            onIncrement: () => _adjustPair(def.id, counter, i, 1),
            onDecrement: () => _adjustPair(def.id, counter, i, -1),
          ),
      ]);
    }

    return _buildCounterCell([
      _buildCounterData(
        editKey: def.id,
        prefixWidget: _counterIcon(def, 36),
        value: counter.amount,
        onIncrement: () => widget.onCounterAdjust(def.id, 1),
        onDecrement: () => widget.onCounterAdjust(def.id, -1),
      ),
    ]);
  }

  Widget _buildRows(List<Widget> cells, int columns) {
    final List<List<Widget>> rows = [];
    for (int i = 0; i < cells.length; i += columns) {
      final int end = i + columns < cells.length ? i + columns : cells.length;
      rows.add(cells.sublist(i, end));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: row,
            ),
          ),
      ],
    );
  }

  Widget _buildGrid() {
    final counters = widget.player.counters.activeCounters;
    final List<Widget> cells = [
      for (final def in Settings.counterDefinitions)
        if (counters[def.id] != null) _buildCounter(def, counters[def.id]!),
      _buildActionCell(
        icon: Icons.add,
        onTap: () => setState(() {
          _editingKey = null;
          _isPicking = true;
        }),
      ),
    ];

    final int columns = cells.length <= 1 ? 1 : (cells.length <= 6 ? 2 : 3);
    return _buildRows(cells, columns);
  }

  void _toggleActive(CounterDefinition def) {
    final counters = widget.player.counters;
    if (counters.isActive(def.id)) {
      counters.remove(def.id);
    } else {
      counters.add(def);
    }
    Settings.savePlayerCounters(_order, counters.activeCounters.keys.toList());
    widget.onCounterAdjust(def.id, 0);
  }

  String? _parkedLabel(CounterDefinition def) {
    if (widget.player.counters.isActive(def.id)) return null;
    final Counter? counter = widget.player.counters.retainedCounters[def.id];
    if (counter == null) return null;
    if (counter is ToggleCounter) return counter.enabled ? 'On' : null;
    if (counter is PairCounter) {
      final List<int> shown = [
        if (counter.amounts[0] > 0) counter.amounts[0],
        if (Settings.hasPartner[_order] && counter.amounts[1] > 0)
          counter.amounts[1],
      ];
      if (shown.isEmpty) return null;
      return shown.join(' · ');
    }
    if (counter.amount <= 0) return null;
    return '${counter.amount}';
  }

  Widget _buildPickerTile(CounterDefinition def) {
    final bool isActive = widget.player.counters.isActive(def.id);
    final String? parked = _parkedLabel(def);
    final bool emphasized = isActive || parked != null;
    final Color color = emphasized ? _textColor : _inactiveColor;

    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4.0),
        decoration: BoxDecoration(
          color: emphasized
              ? _textColor.withValues(alpha: isActive ? 0.15 : 0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(
            color: emphasized ? _textColor : _borderColor,
            width: emphasized ? 2.0 : 1.0,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(8.0),
            onTap: () => _toggleActive(def),
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _counterIcon(def, 36, color: color),
                      if (parked != null) ...[
                        const SizedBox(width: 6),
                        OutlinedText(
                          parked,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                          useOutline: _useOutline,
                          outlineColor: _outlineColor,
                          strokeWidth: 3.0,
                        ),
                      ],
                      const SizedBox(width: 8),
                      OutlinedIcon(
                        isActive ? Icons.check : Icons.add,
                        size: 28,
                        color: color,
                        useOutline: _useOutline,
                        outlineColor: _outlineColor,
                        strokeWidth: 2.0,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPicker() {
    final defs = Settings.counterDefinitions;
    final List<Widget> cells = [
      if (defs.isEmpty)
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: OutlinedText(
                  'Add counters in Settings',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _textColor,
                  ),
                  useOutline: _useOutline,
                  outlineColor: _outlineColor,
                  strokeWidth: 3.0,
                ),
              ),
            ),
          ),
        ),
      for (final def in defs) _buildPickerTile(def),
      _buildActionCell(
        icon: Icons.check,
        label: 'Done',
        onTap: () => setState(() => _isPicking = false),
      ),
    ];

    final int columns = cells.length <= 1
        ? 1
        : cells.length <= 6
        ? 2
        : cells.length <= 12
        ? 3
        : 4;
    return _buildRows(cells, columns);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: EdgeInsets.fromLTRB(4.0, 4.0 + widget.topMargin, 4.0, 4.0),
      child: _isPicking ? _buildPicker() : _buildGrid(),
    );
  }
}
