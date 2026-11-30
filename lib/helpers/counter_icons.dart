import 'package:flutter/material.dart';

import 'counter_icon_list.dart';
import 'outlined_icon.dart';
import 'outlined_text.dart';

class CounterIconOption {
  final String key;
  final IconData? icon;
  final String? glyph;

  const CounterIconOption.icon(this.key, IconData this.icon) : glyph = null;
  const CounterIconOption.glyph(this.key, String this.glyph) : icon = null;
}

class CounterIcons {
  static List<CounterIconOption> get all => counterIconOptions;

  static const CounterIconOption _fallback = CounterIconOption.icon(
    'unknown',
    Icons.help_outline,
  );

  static final Map<String, CounterIconOption> _byKey = {
    for (final option in counterIconOptions) option.key: option,
  };

  static CounterIconOption byKey(String key) => _byKey[key] ?? _fallback;
}

class CounterIcon extends StatelessWidget {
  final String iconKey;
  final double size;
  final Color? color;
  final bool useOutline;
  final Color outlineColor;
  final double strokeWidth;

  const CounterIcon(
    this.iconKey, {
    super.key,
    required this.size,
    this.color,
    this.useOutline = false,
    this.outlineColor = Colors.black,
    this.strokeWidth = 2.5,
  });

  @override
  Widget build(BuildContext context) {
    final option = CounterIcons.byKey(iconKey);
    final Color resolvedColor =
        color ?? IconTheme.of(context).color ?? Colors.black87;
    final String? glyph = option.glyph;

    if (glyph != null) {
      return SizedBox.square(
        dimension: size,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: OutlinedText(
              glyph,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: TextStyle(
                fontSize: glyph.length > 1 ? size * 0.75 : size,
                fontWeight: FontWeight.bold,
                color: resolvedColor,
                height: 1.0,
                leadingDistribution: TextLeadingDistribution.even,
              ),
              useOutline: useOutline,
              outlineColor: outlineColor,
              strokeWidth: strokeWidth,
            ),
          ),
        ),
      );
    }

    return OutlinedIcon(
      option.icon!,
      size: size,
      color: resolvedColor,
      useOutline: useOutline,
      outlineColor: outlineColor,
      strokeWidth: strokeWidth,
    );
  }
}
