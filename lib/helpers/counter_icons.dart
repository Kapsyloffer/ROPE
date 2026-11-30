import 'package:flutter/material.dart';
import 'package:fluttericon/font_awesome5_icons.dart';
import 'package:fluttericon/rpg_awesome_icons.dart';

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
  static const List<CounterIconOption> all = [
    CounterIconOption.glyph('phi', 'Φ'),
    CounterIconOption.glyph('psi', 'Ψ'),
    CounterIconOption.glyph('omega', 'Ω'),
    CounterIconOption.glyph('sigma', 'Σ'),
    CounterIconOption.glyph('delta', 'Δ'),
    CounterIconOption.glyph('infinity', '∞'),
    CounterIconOption.glyph('plus_one', '+1'),
    CounterIconOption.glyph('xp', 'XP'),
    CounterIconOption.icon('crown', RpgAwesome.crown),
    CounterIconOption.icon('shield', Icons.shield_outlined),
    CounterIconOption.icon('bolt', Icons.bolt),
    CounterIconOption.icon('city', Icons.location_city),
    CounterIconOption.icon('dungeon', FontAwesome5.dungeon),
    CounterIconOption.icon('ring', FontAwesome5.ring),
    CounterIconOption.icon('d20', FontAwesome5.dice_d20),
    CounterIconOption.icon('radioactive', RpgAwesome.radioactive),
    CounterIconOption.icon('speed', Icons.speed),
    CounterIconOption.icon('skull', RpgAwesome.skull),
    CounterIconOption.icon('dragon', RpgAwesome.dragon),
    CounterIconOption.icon('flask', RpgAwesome.potion),
    CounterIconOption.icon('tower', RpgAwesome.tower),
    CounterIconOption.icon('castle', RpgAwesome.castle_emblem),
    CounterIconOption.icon('poison_cloud', RpgAwesome.poison_cloud),
    CounterIconOption.icon('sword', RpgAwesome.broadsword),
    CounterIconOption.icon('evil_eye', RpgAwesome.bleeding_eye),
    CounterIconOption.icon('star', Icons.star),
    CounterIconOption.icon('trophy', Icons.emoji_events),
    CounterIconOption.icon('medal', Icons.military_tech),
    CounterIconOption.icon('flag', Icons.flag),
    CounterIconOption.icon('dice', Icons.casino),
    CounterIconOption.icon('cards', Icons.style),
    CounterIconOption.icon('book', Icons.auto_stories),
    CounterIconOption.icon('key', Icons.key),
    CounterIconOption.icon('lock', Icons.lock),
    CounterIconOption.icon('explore', Icons.explore),
    CounterIconOption.icon('hourglass', Icons.hourglass_empty),
    CounterIconOption.icon('repeat', Icons.autorenew),
    CounterIconOption.icon('coin', Icons.monetization_on),
    CounterIconOption.icon('gem', Icons.diamond),
    CounterIconOption.icon('gavel', Icons.gavel),
    CounterIconOption.icon('gear', Icons.settings),
    CounterIconOption.icon('rocket', Icons.rocket_launch),
    CounterIconOption.icon('layers', Icons.layers),
    CounterIconOption.icon('fire', Icons.local_fire_department),
    CounterIconOption.icon('flame', Icons.whatshot),
    CounterIconOption.icon('water', Icons.water_drop),
    CounterIconOption.icon('waves', Icons.waves),
    CounterIconOption.icon('snow', Icons.ac_unit),
    CounterIconOption.icon('cloud', Icons.cloud),
    CounterIconOption.icon('storm', Icons.thunderstorm),
    CounterIconOption.icon('sun', Icons.light_mode),
    CounterIconOption.icon('moon', Icons.dark_mode),
    CounterIconOption.icon('mountain', Icons.landscape),
    CounterIconOption.icon('terrain', Icons.terrain),
    CounterIconOption.icon('forest', Icons.forest),
    CounterIconOption.icon('leaf', Icons.eco),
    CounterIconOption.icon('flower', Icons.local_florist),
    CounterIconOption.icon('grass', Icons.grass),
    CounterIconOption.icon('spa', Icons.spa),
    CounterIconOption.icon('sparkle', Icons.auto_awesome),
    CounterIconOption.icon('eternal', Icons.all_inclusive),
    CounterIconOption.icon('heart', Icons.favorite),
    CounterIconOption.icon('heart_broken', Icons.heart_broken),
    CounterIconOption.icon('blood', Icons.bloodtype),
    CounterIconOption.icon('healing', Icons.healing),
    CounterIconOption.icon('potion', Icons.medication),
    CounterIconOption.icon('danger', Icons.dangerous),
    CounterIconOption.icon('sick', Icons.sick),
    CounterIconOption.icon('virus', Icons.coronavirus),
    CounterIconOption.icon('science', Icons.science),
    CounterIconOption.icon('mind', Icons.psychology),
    CounterIconOption.icon('eye', Icons.visibility),
    CounterIconOption.icon('paw', Icons.pets),
    CounterIconOption.icon('bug', Icons.bug_report),
    CounterIconOption.icon('pest', Icons.pest_control),
    CounterIconOption.icon('egg', Icons.egg),
    CounterIconOption.icon('face', Icons.face),
    CounterIconOption.icon('group', Icons.group),
    CounterIconOption.icon('hand', Icons.front_hand),
    CounterIconOption.icon('robot', Icons.smart_toy),
    CounterIconOption.icon('construct', Icons.construction),
  ];

  static const CounterIconOption _fallback = CounterIconOption.icon(
    'unknown',
    Icons.help_outline,
  );

  static final Map<String, CounterIconOption> _byKey = {
    for (final option in all) option.key: option,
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
