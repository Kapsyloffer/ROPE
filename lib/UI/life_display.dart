import 'dart:async' as async;

import 'package:flutter/material.dart';

import '../models/player.dart';
import '../models/settings.dart';
import '../models/counters.dart';
import '../helpers/outlined_text.dart';
import '../helpers/outlined_icon.dart';
import '../helpers/counter_icons.dart';

class LifeDisplay extends StatefulWidget {
  final Player player;
  final void Function(int) onLifeAdjust;
  final VoidCallback? onTimerTap;

  const LifeDisplay({
    super.key,
    required this.player,
    required this.onLifeAdjust,
    this.onTimerTap,
  });

  @override
  State<LifeDisplay> createState() => _LifeDisplayState();
}

class _LifeDisplayState extends State<LifeDisplay> {
  static const double _counterItemWidth = 60;
  static const double _counterSpacing = 12;
  static const double _ellipsisWidth = 20;

  int _lifeDelta = 0;
  bool _showLifeDelta = false;
  async.Timer? _lifeDeltaTimer;
  async.Timer? _lifeDeltaHideTimer;
  double _lifeDeltaOpacity = 0.0;

  int _lastLife = 0;

  async.Timer? _initialHoldTimer;
  async.Timer? _periodicHoldTimer;
  bool _isHolding = false;

  async.Timer? _counterPageTimer;
  int _counterPageSeconds = 0;
  int _counterPage = 0;
  int _counterPageCount = 1;

  @override
  void initState() {
    super.initState();
    _lastLife = widget.player.curLife;
    _startCounterPaging();
  }

  void _startCounterPaging() {
    _counterPageTimer?.cancel();
    _counterPageSeconds = Settings.counterPageSeconds;
    _counterPageTimer = async.Timer.periodic(
      Duration(seconds: _counterPageSeconds),
      (_) {
        if (mounted && _counterPageCount > 1) {
          setState(
            () => _counterPage = (_counterPage + 1) % _counterPageCount,
          );
        }
      },
    );
  }

  @override
  void didUpdateWidget(covariant LifeDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_counterPageSeconds != Settings.counterPageSeconds) {
      _startCounterPaging();
    }

    if (oldWidget.player != widget.player) {
      _lifeDeltaTimer?.cancel();
      _lifeDeltaHideTimer?.cancel();
      _initialHoldTimer?.cancel();
      _periodicHoldTimer?.cancel();

      _lifeDelta = 0;
      _lifeDeltaOpacity = 0.0;
      _showLifeDelta = false;
      _isHolding = false;
      _lastLife = widget.player.curLife;
      _counterPage = 0;
      return;
    }

    int diff = widget.player.curLife - _lastLife;
    if (diff != 0) {
      _lifeDelta += diff;
      _showLifeDelta = true;
      _lifeDeltaOpacity = 1.0;

      _lifeDeltaTimer?.cancel();
      _lifeDeltaHideTimer?.cancel();

      _lifeDeltaTimer = async.Timer(const Duration(milliseconds: 1200), () {
        if (mounted) {
          setState(() {
            _lifeDeltaOpacity = 0.0;
          });

          _lifeDeltaHideTimer = async.Timer(
            const Duration(milliseconds: 300),
            () {
              if (mounted && _lifeDeltaOpacity == 0.0) {
                setState(() {
                  _showLifeDelta = false;
                  _lifeDelta = 0;
                });
              }
            },
          );
        }
      });
    }
    _lastLife = widget.player.curLife;
  }

  void _handleLifeAdjust(int amount) {
    widget.onLifeAdjust(amount);
  }

  void _handleTapDown(int amount) {
    _isHolding = false;
    _initialHoldTimer?.cancel();
    _periodicHoldTimer?.cancel();

    _initialHoldTimer = async.Timer(const Duration(milliseconds: 500), () {
      _isHolding = true;
      _handleLifeAdjust(amount * 10);
      _periodicHoldTimer = async.Timer.periodic(
        const Duration(milliseconds: 500),
        (t) {
          _handleLifeAdjust(amount * 10);
        },
      );
    });
  }

  void _handleTapUp() {
    _initialHoldTimer?.cancel();
    _periodicHoldTimer?.cancel();
  }

  void _handleTapCancel() {
    _initialHoldTimer?.cancel();
    _periodicHoldTimer?.cancel();
    _isHolding = false;
  }

  Widget _buildAdjustButton(IconData icon, int amount) {
    bool useOutline = Settings.playerUseOutline[widget.player.order];
    Color outlineColor = Settings.playerOutlineColors[widget.player.order];

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (!_isHolding) _handleLifeAdjust(amount);
          },
          onTapDown: (_) => _handleTapDown(amount),
          onTapUp: (_) => _handleTapUp(),
          onTapCancel: _handleTapCancel,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: OutlinedIcon(
                icon,
                size: 48,
                color: widget.player.alive
                    ? Settings.playerTextColors[widget.player.order]
                    : Colors.red,
                useOutline: useOutline,
                outlineColor: outlineColor,
                strokeWidth: 3.0,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color get _rowTextColor => widget.player.alive
      ? Settings.playerTextColors[widget.player.order]
      : Colors.red;

  Widget _rowText(String text) {
    return OutlinedText(
      text,
      style: TextStyle(
        color: _rowTextColor,
        fontWeight: FontWeight.bold,
        fontSize: 16,
        height: 1.0,
      ),
      useOutline: Settings.playerUseOutline[widget.player.order],
      outlineColor: Settings.playerOutlineColors[widget.player.order],
      strokeWidth: 2.0,
    );
  }

  List<Widget> _buildActiveCounterItems() {
    final counters = widget.player.counters.activeCounters;
    final bool hasPartner = Settings.hasPartner[widget.player.order];
    final List<Widget> activeIcons = [];

    Widget buildItem(CounterDefinition def, [String? text]) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CounterIcon(
            def.icon,
            size: 20,
            color: _rowTextColor,
            useOutline: Settings.playerUseOutline[widget.player.order],
            outlineColor: Settings.playerOutlineColors[widget.player.order],
            strokeWidth: 2.0,
          ),
          if (text != null) ...[const SizedBox(width: 4), _rowText(text)],
        ],
      );
    }

    for (final def in Settings.counterDefinitions) {
      final Counter? counter = counters[def.id];
      if (counter == null) continue;

      if (counter is ToggleCounter) {
        if (counter.enabled) activeIcons.add(buildItem(def));
      } else if (counter is PairCounter) {
        if (counter.amounts[0] > 0) {
          activeIcons.add(buildItem(def, '${counter.amounts[0]}'));
        }
        if (hasPartner && counter.amounts[1] > 0) {
          activeIcons.add(buildItem(def, '${counter.amounts[1]}'));
        }
      } else if (counter.amount > 0) {
        activeIcons.add(buildItem(def, '${counter.amount}'));
      }
    }

    return activeIcons;
  }

  /// A single line of active counters. If they don't all fit, the line
  /// pages through them with "…" marking that more come before/after.
  Widget _buildActiveCountersRow() {
    final List<Widget> items = _buildActiveCounterItems();
    if (items.isEmpty) {
      _counterPageCount = 1;
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final double slot = _counterItemWidth + _counterSpacing;
        final bool fitsAll =
            items.length * slot - _counterSpacing <= constraints.maxWidth;
        final double available = fitsAll
            ? constraints.maxWidth
            : constraints.maxWidth - 2 * (_ellipsisWidth + 4);
        final int perPage = fitsAll
            ? items.length
            : ((available + _counterSpacing) / slot).floor().clamp(
                1,
                items.length,
              );

        final int pageCount = (items.length / perPage).ceil();
        _counterPageCount = pageCount;
        final int page = _counterPage % pageCount;
        final bool hasPrev = page > 0;
        final bool hasNext = page < pageCount - 1;

        final List<Widget> pageItems = items.sublist(
          page * perPage,
          (page * perPage + perPage).clamp(0, items.length),
        );

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: FittedBox(
            key: ValueKey('$page/$pageCount'),
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasPrev) ...[_rowText('…'), const SizedBox(width: 4)],
                for (int i = 0; i < pageItems.length; i++) ...[
                  if (i > 0) const SizedBox(width: _counterSpacing),
                  pageItems[i],
                ],
                if (hasNext) ...[const SizedBox(width: 4), _rowText('…')],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _lifeDeltaTimer?.cancel();
    _lifeDeltaHideTimer?.cancel();
    _initialHoldTimer?.cancel();
    _periodicHoldTimer?.cancel();
    _counterPageTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildAdjustButton(Icons.remove, -1),
          Expanded(
            flex: 2,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: (Settings.passOnCenter && Settings.useTimer)
                  ? widget.onTimerTap
                  : null,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    height: 24,
                    child: IgnorePointer(child: _buildActiveCountersRow()),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: OutlinedText(
                      '${widget.player.curLife}',
                      style: TextStyle(
                        fontSize: 80,
                        fontWeight: FontWeight.bold,
                        color: widget.player.alive
                            ? Settings.playerTextColors[widget.player.order]
                            : Colors.red,
                      ),
                      useOutline:
                          Settings.playerUseOutline[widget.player.order],
                      outlineColor:
                          Settings.playerOutlineColors[widget.player.order],
                      strokeWidth: 4.0,
                    ),
                  ),
                  if (_showLifeDelta && _lifeDelta != 0)
                    Positioned(
                      top: 12,
                      left: _lifeDelta < 0 ? 8 : null,
                      right: _lifeDelta > 0 ? 8 : null,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: _lifeDeltaOpacity,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: OutlinedText(
                            _lifeDelta > 0 ? '+$_lifeDelta' : '$_lifeDelta',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: widget.player.alive
                                  ? Settings.playerTextColors[widget
                                        .player
                                        .order]
                                  : Colors.red,
                            ),
                            useOutline:
                                Settings.playerUseOutline[widget.player.order],
                            outlineColor: Settings
                                .playerOutlineColors[widget.player.order],
                            strokeWidth: 3.0,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          _buildAdjustButton(Icons.add, 1),
        ],
      ),
    );
  }
}
