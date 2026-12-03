import 'dart:async' as async;
import 'dart:io';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/player.dart';
import '../models/settings.dart';

import 'life_display.dart';
import 'commander_damage_grid.dart';
import 'counters_grid.dart';
import 'timer_display.dart';

class PlayerWidget extends StatefulWidget {
  final Player player;
  final VoidCallback onTimerTap;
  final void Function(int) onLifeAdjust;
  final void Function(double) onTimeAdjust;
  final void Function(int, int, int) onCommanderDamageAdjust;
  final void Function(String, int) onCounterAdjust;
  final VoidCallback onTimerLongPress;
  final VoidCallback? onPriorityCheck;
  final int rotations;
  final int resetTrigger;
  final ValueNotifier<int> highlightedNotifier;
  final bool isNextInQueue;
  final double counterTopMargin;

  const PlayerWidget({
    super.key,
    required this.player,
    required this.onTimerTap,
    required this.onLifeAdjust,
    required this.onTimeAdjust,
    required this.onCommanderDamageAdjust,
    required this.onCounterAdjust,
    required this.onTimerLongPress,
    required this.highlightedNotifier,
    required this.isNextInQueue,
    this.onPriorityCheck,
    this.rotations = 0,
    this.resetTrigger = 0,
    this.counterTopMargin = 0.0,
  });

  @override
  State<PlayerWidget> createState() => _PlayerWidgetState();
}

class _PlayerWidgetState extends State<PlayerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  int _lastLife = 0;
  int _lastPoison = 0;
  bool _isFlashing = false;
  bool _isTimerFlashing = false;
  bool _isBurnTriggered = false;
  async.Timer? _flashTimer;
  async.Timer? _timerFlashTimer;

  @override
  void initState() {
    super.initState();
    _lastLife = widget.player.curLife;
    _lastPoison = widget.player.counters.activeCounters['poison']?.amount ?? 0;
    widget.player.onBurnVisual = _handleBurnVisual;
    _flipController = AnimationController(
      vsync: this,
      value: 0.0,
      lowerBound: -1.5,
      upperBound: 1.5,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _handleBurnVisual() {
    _isBurnTriggered = true;
    if (Settings.burnMode == BurnMode.time && Settings.useTimer) {
      _triggerTimerFlash(needsSetState: true);
    } else {
      _triggerFlash(needsSetState: true);
    }
  }

  void _triggerFlash({bool needsSetState = true}) {
    if (!mounted) return;
    _flashTimer?.cancel();
    if (needsSetState) {
      setState(() {
        _isFlashing = true;
      });
    } else {
      _isFlashing = true;
    }
    _flashTimer = async.Timer(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() {
          _isFlashing = false;
        });
      }
    });
  }

  void _triggerTimerFlash({bool needsSetState = true}) {
    if (!mounted) return;
    _timerFlashTimer?.cancel();
    if (needsSetState) {
      setState(() {
        _isTimerFlashing = true;
      });
    } else {
      _isTimerFlashing = true;
    }
    _timerFlashTimer = async.Timer(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() {
          _isTimerFlashing = false;
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant PlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    final int currentPoison =
        widget.player.counters.activeCounters['poison']?.amount ?? 0;

    if (oldWidget.player != widget.player) {
      if (oldWidget.player.onBurnVisual == _handleBurnVisual) {
        oldWidget.player.onBurnVisual = null;
      }
      widget.player.onBurnVisual = _handleBurnVisual;
      _flashTimer?.cancel();
      _timerFlashTimer?.cancel();
      _isFlashing = false;
      _isTimerFlashing = false;
      _isBurnTriggered = false;
      _lastLife = widget.player.curLife;
      _lastPoison = currentPoison;
    } else {
      final bool fromBurn = _isBurnTriggered;
      _isBurnTriggered = false;

      final int lifeDiff = widget.player.curLife - _lastLife;
      final int poisonDiff = currentPoison - _lastPoison;

      if (lifeDiff < 0 || poisonDiff > 0) {
        if (!fromBurn) {
          HapticFeedback.mediumImpact();
          _triggerFlash(needsSetState: false);
        }
      } else if (lifeDiff > 0) {
        HapticFeedback.lightImpact();
      }

      _lastLife = widget.player.curLife;
      _lastPoison = currentPoison;
    }

    if (oldWidget.resetTrigger != widget.resetTrigger) {
      _flipController.animateTo(0.0, curve: Curves.easeInOut);
    } else if (_flipController.value < _minFlip ||
        _flipController.value > _maxFlip) {
      _flipController.animateTo(0.0, curve: Curves.easeInOut);
    }
  }

  @override
  void dispose() {
    if (widget.player.onBurnVisual == _handleBurnVisual) {
      widget.player.onBurnVisual = null;
    }
    _flashTimer?.cancel();
    _timerFlashTimer?.cancel();
    _flipController.dispose();
    super.dispose();
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    final double height = context.size?.height ?? 300.0;
    double delta = details.primaryDelta! / height;
    final double v = _flipController.value;

    if (delta > 0 && v <= _minFlip) {
      if (_minFlip == 0.0) return;
      if (v < -1.0) delta *= 0.25;
    } else if (delta < 0 && v >= _maxFlip) {
      if (_maxFlip == 0.0) return;
      if (v > 1.0) delta *= 0.25;
    }

    _flipController.value -= delta;
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    double target = 0.0;
    final double velocity = details.primaryVelocity ?? 0.0;

    if (velocity < -400) {
      target = (_flipController.value + 0.5).ceilToDouble().clamp(
        _minFlip,
        _maxFlip,
      );
    } else if (velocity > 400) {
      target = (_flipController.value - 0.5).floorToDouble().clamp(
        _minFlip,
        _maxFlip,
      );
    } else {
      if (_flipController.value > 0.5 && _maxFlip > 0) {
        target = 1.0;
      } else if (_flipController.value < -0.5 && _minFlip < 0) {
        target = -1.0;
      }
    }

    _flipController.animateTo(target, curve: Curves.easeOutCubic);
  }

  double get _minFlip => Settings.useCommanderDamage ? -1.0 : 0.0;
  double get _maxFlip => Settings.useCounters ? 1.0 : 0.0;

  ImageProvider _getImageProvider(String path) {
    if (path.startsWith('http')) {
      return CachedNetworkImageProvider(path);
    } else {
      return FileImage(File(path));
    }
  }

  Widget _buildFlipFace({
    required Widget child,
    required double offset,
    required double val,
    required int activeIndex,
  }) {
    final double dy = offset - val;

    if (dy.abs() >= 1.0) {
      return const SizedBox.shrink();
    }

    bool isIgnoring = false;
    if (activeIndex == -1) {
      isIgnoring = val > -0.5;
    } else if (activeIndex == 0) {
      isIgnoring = val.abs() >= 0.5;
    } else if (activeIndex == 1) {
      isIgnoring = val < 0.5;
    }

    final double t = dy.abs().clamp(0.0, 1.0);
    return FractionalTranslation(
      translation: Offset(0, dy),
      child: Opacity(
        opacity: 1.0 - (t * 0.4),
        child: Transform.scale(
          scale: 1.0 - (t * 0.08),
          child: IgnorePointer(ignoring: isIgnoring, child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: widget.player.alive
            ? Settings.playerColors[widget.player.order]
            : Colors.grey.shade800,
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (Settings.playerImageUrls[widget.player.order].isNotEmpty)
                  Expanded(
                    child: Image(
                      image: _getImageProvider(
                        Settings.playerImageUrls[widget.player.order],
                      ),
                      fit: BoxFit.cover,
                      color: widget.player.alive ? null : Colors.black54,
                      colorBlendMode: widget.player.alive
                          ? null
                          : BlendMode.darken,
                    ),
                  ),
                if (Settings.hasPartner[widget.player.order] &&
                    Settings
                        .playerPartnerImageUrls[widget.player.order]
                        .isNotEmpty)
                  Expanded(
                    child: Image(
                      image: _getImageProvider(
                        Settings.playerPartnerImageUrls[widget.player.order],
                      ),
                      fit: BoxFit.cover,
                      color: widget.player.alive ? null : Colors.black54,
                      colorBlendMode: widget.player.alive
                          ? null
                          : BlendMode.darken,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            children: [
              Expanded(
                flex: 2,
                child: Stack(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onVerticalDragUpdate: _onVerticalDragUpdate,
                      onVerticalDragEnd: _onVerticalDragEnd,
                      child: ClipRect(
                        child: AnimatedBuilder(
                          animation: _flipController,
                          builder: (context, child) {
                            double val = _flipController.value;
                            return Stack(
                              fit: StackFit.expand,
                              children: [
                                if (Settings.useCommanderDamage) ...[
                                  _buildFlipFace(
                                    offset: -1.0,
                                    val: val,
                                    activeIndex: -1,
                                    child: CommanderDamageGrid(
                                      key: ValueKey(
                                        '${widget.player.order}_commander',
                                      ),
                                      player: widget.player,
                                      onCommanderDamageAdjust:
                                          widget.onCommanderDamageAdjust,
                                      rotations: widget.rotations,
                                      isVisible: val <= -0.5,
                                    ),
                                  ),
                                ],
                                _buildFlipFace(
                                  offset: 0.0,
                                  val: val,
                                  activeIndex: 0,
                                  child: LifeDisplay(
                                    key: ValueKey(
                                      '${widget.player.order}_life',
                                    ),
                                    player: widget.player,
                                    onTimerTap: widget.onTimerTap,
                                    onLifeAdjust: widget.onLifeAdjust,
                                    topMargin: widget.counterTopMargin,
                                  ),
                                ),
                                if (Settings.useCounters) ...[
                                  _buildFlipFace(
                                    offset: 1.0,
                                    val: val,
                                    activeIndex: 1,
                                    child: CountersGrid(
                                      key: ValueKey(
                                        '${widget.player.order}_counters',
                                      ),
                                      player: widget.player,
                                      onCounterAdjust: widget.onCounterAdjust,
                                      isVisible: val >= 0.5,
                                      topMargin: widget.counterTopMargin,
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ValueListenableBuilder<int>(
                          valueListenable: widget.highlightedNotifier,
                          builder: (context, highlightedIndex, child) {
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: highlightedIndex == widget.player.order
                                      ? Colors.white
                                      : Colors.transparent,
                                  width: 8.0,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          color: _isFlashing
                              ? Colors.black.withOpacity(0.15)
                              : Colors.transparent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (Settings.useTimer)
                Expanded(
                  flex: 1,
                  child: Stack(
                    children: [
                      TimerDisplay(
                        key: ValueKey(widget.player.order),
                        player: widget.player,
                        isNextInQueue: widget.isNextInQueue,
                        onTimerTap: widget.onTimerTap,
                        onTimerLongPress: widget.onTimerLongPress,
                        onTimeAdjust: widget.onTimeAdjust,
                        onPriorityCheck: widget.onPriorityCheck,
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            color: _isTimerFlashing
                                ? Colors.black.withValues(alpha: 0.3)
                                : Colors.transparent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    if (widget.rotations > 0) {
      return RotatedBox(quarterTurns: widget.rotations, child: content);
    }
    return content;
  }
}
