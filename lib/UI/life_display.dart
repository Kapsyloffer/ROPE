import 'dart:async' as async;
import 'dart:io';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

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
  final double topMargin;

  const LifeDisplay({
    super.key,
    required this.player,
    required this.onLifeAdjust,
    this.onTimerTap,
    this.topMargin = 0.0,
  });

  @override
  State<LifeDisplay> createState() => _LifeDisplayState();
}

class _LifeDisplayState extends State<LifeDisplay> {
  static const double _counterSpacing = 12;
  static const double _commanderSpacing = 6;

  int _lifeDelta = 0;
  bool _showLifeDelta = false;
  async.Timer? _lifeDeltaTimer;
  async.Timer? _lifeDeltaHideTimer;
  double _lifeDeltaOpacity = 0.0;

  int _lastLife = 0;

  async.Timer? _initialHoldTimer;
  async.Timer? _periodicHoldTimer;
  bool _isHolding = false;

  @override
  void initState() {
    super.initState();
    _lastLife = widget.player.curLife;
  }

  @override
  void didUpdateWidget(covariant LifeDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);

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

  ImageProvider _getImageProvider(String path) {
    if (path.startsWith('http')) {
      return CachedNetworkImageProvider(path);
    } else {
      return FileImage(File(path));
    }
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

  Widget _buildChevron({required bool pointingUp}) {
    final bool useOutline = Settings.playerUseOutline[widget.player.order];
    final Color outlineColor =
        Settings.playerOutlineColors[widget.player.order];

    return CustomPaint(
      size: const Size(22, 7),
      painter: _ChevronPainter(
        pointingUp: pointingUp,
        color: _rowTextColor,
        outlineColor: useOutline ? outlineColor : null,
      ),
    );
  }

  List<Widget> _buildActiveCounterItems() {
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
      final Counter? counter = widget.player.counters.lookup(def.id);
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

  Widget _buildActiveCountersRow() {
    final List<Widget> items = _buildActiveCounterItems();
    if (items.isEmpty) return const SizedBox.shrink();

    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: _counterSpacing),
          items[i],
        ],
      ],
    );

    return _CounterMarquee(child: row);
  }

  static const double _commanderRowBaseHeight = 24.0;

  double _commanderRowHeight(double maxHeight) =>
      (maxHeight * 0.1).clamp(16.0, 56.0);

  List<Widget> _buildCommanderDamageItems({double scale = 1.0}) {
    final commanders = widget.player.commanderDamage.commanders;
    final int count = math.min(Settings.players, commanders.length);
    final List<Widget> badges = [];

    for (int i = 0; i < count; i++) {
      final cmd = commanders[i];
      final bool hasPartner = Settings.hasPartner[i];
      final int d0 = cmd.damageDealt[0];
      final int d1 = hasPartner ? cmd.damageDealt[1] : 0;

      if (d0 <= 0 && d1 <= 0) continue;

      final Color bgColor = Settings.playerColors[i];
      final Color textColor = Settings.playerTextColors[i];
      final bool useOutline = Settings.playerUseOutline[i];
      final Color outlineColor = Settings.playerOutlineColors[i];
      final String imageUrl = Settings.playerImageUrls[i];
      final String partnerImageUrl = hasPartner
          ? Settings.playerPartnerImageUrls[i]
          : '';
      final bool hasAnyImage =
          imageUrl.isNotEmpty || partnerImageUrl.isNotEmpty;

      Widget damageText(int value) {
        return OutlinedText(
          '$value',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 13 * scale,
            height: 1.0,
          ),
          useOutline: useOutline,
          outlineColor: outlineColor,
          strokeWidth: 2.0 * scale,
        );
      }

      badges.add(
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(5 * scale),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5 * scale),
            border: Border.all(
              color: textColor.withValues(alpha: 0.45),
              width: 2.0 * scale,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (hasAnyImage)
                Positioned.fill(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (imageUrl.isNotEmpty)
                        Expanded(
                          child: Image(
                            image: _getImageProvider(imageUrl),
                            fit: BoxFit.cover,
                          ),
                        ),
                      if (partnerImageUrl.isNotEmpty)
                        Expanded(
                          child: Image(
                            image: _getImageProvider(partnerImageUrl),
                            fit: BoxFit.cover,
                          ),
                        ),
                    ],
                  ),
                ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 6 * scale,
                  vertical: 3 * scale,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    damageText(d0),
                    if (hasPartner) ...[
                      Container(
                        width: 1 * scale,
                        height: 11 * scale,
                        margin: EdgeInsets.symmetric(horizontal: 4 * scale),
                        color: textColor.withValues(alpha: 0.4),
                      ),
                      damageText(d1),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return badges;
  }

  Widget _buildCommanderDamageRow(List<Widget> items, double scale) {
    if (items.isEmpty) return const SizedBox.shrink();

    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(width: _commanderSpacing * scale),
          items[i],
        ],
      ],
    );

    return _CounterMarquee(child: row);
  }

  @override
  void dispose() {
    _lifeDeltaTimer?.cancel();
    _lifeDeltaHideTimer?.cancel();
    _initialHoldTimer?.cancel();
    _periodicHoldTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool showCounterRow = Settings.showCounterRow && Settings.useCounters;
    final bool showCommanderRow =
        Settings.showCommanderDamageRow && Settings.useCommanderDamage;
    final bool counterRowVisible =
        showCounterRow && _buildActiveCounterItems().isNotEmpty;
    final bool showBottomChevron =
        Settings.showSwipePills &&
        Settings.useCommanderDamage &&
        !counterRowVisible;
    final double notchInset = (!Settings.useTimer && Settings.players == 2)
        ? MediaQuery.viewPaddingOf(context).top
        : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double noTimerMargin = Settings.useTimer
            ? 0.0
            : Settings.players == 2
            ? math.max(constraints.maxHeight * 0.15, notchInset + 8.0)
            : (constraints.maxHeight * 0.12).clamp(12.0, 56.0);

        final double commanderRowHeight = _commanderRowHeight(
          constraints.maxHeight,
        );
        final double commanderScale =
            commanderRowHeight / _commanderRowBaseHeight;
        final List<Widget> commanderItems = showCommanderRow
            ? _buildCommanderDamageItems(scale: commanderScale)
            : const [];
        final bool showTopChevron =
            Settings.showSwipePills &&
            Settings.useCounters &&
            commanderItems.isEmpty;

        return Stack(
          fit: StackFit.expand,
          children: [
            Row(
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
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: OutlinedText(
                            '${widget.player.curLife}',
                            style: TextStyle(
                              fontSize: 80,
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
                                  _lifeDelta > 0
                                      ? '+$_lifeDelta'
                                      : '$_lifeDelta',
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.bold,
                                    color: widget.player.alive
                                        ? Settings.playerTextColors[widget
                                              .player
                                              .order]
                                        : Colors.red,
                                  ),
                                  useOutline: Settings
                                      .playerUseOutline[widget.player.order],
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
            if (showTopChevron)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                top: 4 + widget.topMargin,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(child: _buildChevron(pointingUp: false)),
                ),
              ),
            if (showCommanderRow)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                top: (showTopChevron ? 14 : 4) + widget.topMargin,
                left: 8,
                right: 8,
                height: commanderRowHeight,
                child: IgnorePointer(
                  child: _buildCommanderDamageRow(
                    commanderItems,
                    commanderScale,
                  ),
                ),
              ),
            if (showBottomChevron)
              Positioned(
                bottom: 4 + notchInset,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(child: _buildChevron(pointingUp: true)),
                ),
              ),
            if (showCounterRow)
              Positioned(
                bottom: (showBottomChevron ? 14 : 4) + noTimerMargin,
                left: 8,
                right: 8,
                height: 24,
                child: IgnorePointer(child: _buildActiveCountersRow()),
              ),
          ],
        );
      },
    );
  }
}

class _ChevronPainter extends CustomPainter {
  final bool pointingUp;
  final Color color;
  final Color? outlineColor;

  _ChevronPainter({
    required this.pointingUp,
    required this.color,
    this.outlineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path();
    if (pointingUp) {
      path.moveTo(0, size.height);
      path.lineTo(size.width / 2, 0);
      path.lineTo(size.width, size.height);
    } else {
      path.moveTo(0, 0);
      path.lineTo(size.width / 2, size.height);
      path.lineTo(size.width, 0);
    }

    if (outlineColor != null) {
      final Paint outlinePaint = Paint()
        ..color = outlineColor!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, outlinePaint);
    }

    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChevronPainter oldDelegate) {
    return oldDelegate.pointingUp != pointingUp ||
        oldDelegate.color != color ||
        oldDelegate.outlineColor != outlineColor;
  }
}

class _CounterMarquee extends StatefulWidget {
  final Widget child;

  const _CounterMarquee({required this.child});

  @override
  State<_CounterMarquee> createState() => _CounterMarqueeState();
}

class _CounterMarqueeState extends State<_CounterMarquee>
    with SingleTickerProviderStateMixin {
  static const double _gap = 32.0;
  static const double _pixelsPerSecond = 35.0;

  late final AnimationController _controller;
  double _contentWidth = 0;
  double _viewportWidth = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncAnimation() {
    final bool shouldScroll =
        _viewportWidth > 0 && _contentWidth > _viewportWidth;
    if (!shouldScroll) {
      if (_controller.isAnimating || _controller.value != 0.0) {
        _controller.stop();
        _controller.value = 0.0;
      }
      return;
    }

    final int durationMs = ((_contentWidth + _gap) / _pixelsPerSecond * 1000)
        .round()
        .clamp(1000, 600000);
    if (_controller.duration?.inMilliseconds != durationMs) {
      _controller.duration = Duration(milliseconds: durationMs);
      _controller.repeat();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  void _onContentSize(Size size) {
    if (!mounted || (size.width - _contentWidth).abs() < 0.5) return;
    setState(() {
      _contentWidth = size.width;
      _syncAnimation();
    });
  }

  void _onViewportWidth(double width) {
    if ((width - _viewportWidth).abs() < 0.5) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || (width - _viewportWidth).abs() < 0.5) return;
      setState(() {
        _viewportWidth = width;
        _syncAnimation();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _onViewportWidth(constraints.maxWidth);
        final bool shouldScroll =
            _viewportWidth > 0 && _contentWidth > _viewportWidth;

        if (!shouldScroll) {
          return ClipRect(
            child: OverflowBox(
              minWidth: 0,
              maxWidth: double.infinity,
              alignment: Alignment.center,
              child: _MeasureSize(
                onChange: _onContentSize,
                child: widget.child,
              ),
            ),
          );
        }

        return ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              Colors.transparent,
              Colors.black,
              Colors.black,
              Colors.transparent,
            ],
            stops: [0.0, 0.06, 0.94, 1.0],
          ).createShader(bounds),
          blendMode: BlendMode.dstIn,
          child: ClipRect(
            child: OverflowBox(
              minWidth: 0,
              maxWidth: double.infinity,
              alignment: Alignment.centerLeft,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final double dx = -_controller.value * (_contentWidth + _gap);
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: child,
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MeasureSize(onChange: _onContentSize, child: widget.child),
                    const SizedBox(width: _gap),
                    widget.child,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MeasureSize extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onChange;

  const _MeasureSize({required this.onChange, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _MeasureSizeRenderObject(onChange);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _MeasureSizeRenderObject renderObject,
  ) {
    renderObject.onChange = onChange;
  }
}

class _MeasureSizeRenderObject extends RenderProxyBox {
  ValueChanged<Size> onChange;
  Size? _oldSize;

  _MeasureSizeRenderObject(this.onChange);

  @override
  void performLayout() {
    super.performLayout();
    final Size? newSize = child?.size;
    if (newSize == null || _oldSize == newSize) return;
    _oldSize = newSize;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      onChange(newSize);
    });
  }
}
