import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'counters.dart';

enum BurnMode { damage, poison, time }

class Settings {
  static int players = 4;
  static int startLife = 40;

  static List<Color> playerColors = [
    Colors.amber.shade200,
    Colors.blue.shade200,
    Colors.purple.shade200,
    Colors.red.shade200,
    Colors.green.shade200,
    Colors.grey.shade300,
  ];
  static List<Color> playerTextColors = [
    Colors.black87,
    Colors.black87,
    Colors.black87,
    Colors.black87,
    Colors.black87,
    Colors.black87,
  ];
  static List<Color> playerOutlineColors = [
    Colors.black,
    Colors.black,
    Colors.black,
    Colors.black,
    Colors.black,
    Colors.black,
  ];
  static List<bool> playerUseOutline = [
    false,
    false,
    false,
    false,
    false,
    false,
  ];
  static List<bool> hasPartner = [false, false, false, false, false, false];
  static List<String> playerImageUrls = ['', '', '', '', '', ''];
  static List<String> playerPartnerImageUrls = ['', '', '', '', '', ''];

  static bool useTimer = true;
  static double startTime = 10.0;
  static int increment = 60;
  static bool usePriority = true;
  static int prio = 3;

  static bool useSlowBurn = false;
  static double burnInterval = 1.5;
  static BurnMode burnMode = BurnMode.damage;
  static int burnDamage = 5;
  static int burnPoison = 1;
  static double burnTime = 1.0;

  static bool useCommanderDamage = true;
  static bool useCounters = true;
  static bool useCustomCounters = true;
  static bool passOnCenter = true;
  static bool showSwipePills = true;
  static bool showCounterRow = true;
  static bool showCommanderDamageRow = true;

  static int counterPageSeconds = 3;

  static final List<CounterDefinition> builtInCounterDefinitions =
      List.unmodifiable(CounterDefinition.presets());

  static List<CounterDefinition> customCounterDefinitions =
      CounterDefinition.presets();

  static List<CounterDefinition> get counterDefinitions =>
      useCustomCounters ? customCounterDefinitions : builtInCounterDefinitions;

  static List<CounterDefinition> get defaultCounterDefinitions =>
      counterDefinitions.where((d) => d.isDefault).toList();

  static List<List<String>?> playerCounterIds = [];

  static List<CounterDefinition> countersForPlayer(int order) {
    final List<String>? ids = order < playerCounterIds.length
        ? playerCounterIds[order]
        : null;
    if (ids == null) return defaultCounterDefinitions;
    return counterDefinitions.where((d) => ids.contains(d.id)).toList();
  }

  static void savePlayerCounters(int order, List<String> ids) {
    while (playerCounterIds.length <= order) {
      playerCounterIds.add(null);
    }
    playerCounterIds[order] = List.of(ids);
    prefs.setString('playerCounterIds', jsonEncode(playerCounterIds));
  }

  static CounterDefinition? findCounterDefinition(String id) {
    for (final def in counterDefinitions) {
      if (def.id == id) return def;
    }
    return null;
  }

  static late SharedPreferences prefs;

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    load();
  }

  static void save() {
    prefs.setInt('players', players);
    prefs.setInt('startLife', startLife);
    prefs.setBool('useTimer', useTimer);
    prefs.setDouble('startTime', startTime);
    prefs.setInt('increment', increment);
    prefs.setBool('usePriority', usePriority);
    prefs.setInt('prio', prio);
    prefs.setBool('useSlowBurn', useSlowBurn);
    prefs.setDouble('burnInterval', burnInterval);
    prefs.setInt('burnMode', burnMode.index);
    prefs.setInt('burnDamage', burnDamage);
    prefs.setInt('burnPoison', burnPoison);
    prefs.setDouble('burnTime', burnTime);

    List<String> colorStrings = playerColors
        .map((c) => c.toARGB32().toString())
        .toList();
    List<String> textColorStrings = playerTextColors
        .map((c) => c.toARGB32().toString())
        .toList();
    List<String> outlineColorStrings = playerOutlineColors
        .map((c) => c.toARGB32().toString())
        .toList();

    prefs.setBool('useCommanderDamage', useCommanderDamage);
    prefs.setBool('useCounters', useCounters);
    prefs.setBool('useCustomCounters', useCustomCounters);
    prefs.setBool('passOnCenter', passOnCenter);
    prefs.setBool('showSwipePills', showSwipePills);
    prefs.setBool('showCounterRow', showCounterRow);
    prefs.setBool('showCommanderDamageRow', showCommanderDamageRow);
    prefs.setInt('counterPageSeconds', counterPageSeconds);
    prefs.setString(
      'counterDefinitions',
      jsonEncode(customCounterDefinitions.map((d) => d.toJson()).toList()),
    );
    prefs.setString('playerCounterIds', jsonEncode(playerCounterIds));

    prefs.setStringList('playerColors', colorStrings);
    prefs.setStringList('playerTextColors', textColorStrings);
    prefs.setStringList('playerOutlineColors', outlineColorStrings);

    List<String> useOutlineStrings = playerUseOutline
        .map((p) => p.toString())
        .toList();
    prefs.setStringList('playerUseOutline', useOutlineStrings);

    List<String> partnerStrings = hasPartner.map((p) => p.toString()).toList();
    prefs.setStringList('hasPartner', partnerStrings);
    prefs.setStringList('playerImageUrls', playerImageUrls);
    prefs.setStringList('playerPartnerImageUrls', playerPartnerImageUrls);
  }

  static void load() {
    players = prefs.getInt('players') ?? 4;
    startLife = prefs.getInt('startLife') ?? 40;
    useTimer = prefs.getBool('useTimer') ?? true;

    startTime = (prefs.get('startTime') as num?)?.toDouble() ?? 10.0;
    burnInterval = (prefs.get('burnInterval') as num?)?.toDouble() ?? 1.5;

    increment = prefs.getInt('increment') ?? 60;
    usePriority = prefs.getBool('usePriority') ?? true;
    prio = prefs.getInt('prio') ?? 3;
    useSlowBurn = prefs.getBool('useSlowBurn') ?? false;
    int burnModeIndex = prefs.getInt('burnMode') ?? 0;
    burnMode =
        BurnMode.values[burnModeIndex.clamp(0, BurnMode.values.length - 1)];
    burnDamage = prefs.getInt('burnDamage') ?? prefs.getInt('burnAmount') ?? 5;
    burnPoison = prefs.getInt('burnPoison') ?? 1;
    burnTime = (prefs.get('burnTime') as num?)?.toDouble() ?? 1.0;
    useCommanderDamage = prefs.getBool('useCommanderDamage') ?? true;
    useCounters = prefs.getBool('useCounters') ?? true;
    useCustomCounters = prefs.getBool('useCustomCounters') ?? true;
    passOnCenter = prefs.getBool('passOnCenter') ?? false;
    showSwipePills = prefs.getBool('showSwipePills') ?? true;
    showCounterRow = prefs.getBool('showCounterRow') ?? true;
    showCommanderDamageRow = prefs.getBool('showCommanderDamageRow') ?? true;
    counterPageSeconds = (prefs.getInt('counterPageSeconds') ?? 3).clamp(1, 60);
    customCounterDefinitions = _loadCounterDefinitions();
    playerCounterIds = _loadPlayerCounterIds();

    List<Color> defaultColors = [
      Colors.amber.shade200,
      Colors.blue.shade200,
      Colors.purple.shade200,
      Colors.red.shade200,
      Colors.green.shade200,
      Colors.grey.shade300,
    ];

    List<String>? colors = prefs.getStringList('playerColors');
    if (colors != null && colors.isNotEmpty) {
      playerColors = colors.map((c) => Color(int.parse(c))).toList();
    } else {
      playerColors = [];
    }
    while (playerColors.length < players) {
      int index = playerColors.length;
      playerColors.add(
        index < defaultColors.length
            ? defaultColors[index]
            : Colors.grey.shade300,
      );
    }

    List<String>? textColors = prefs.getStringList('playerTextColors');
    if (textColors != null && textColors.isNotEmpty) {
      playerTextColors = textColors.map((c) => Color(int.parse(c))).toList();
    } else {
      playerTextColors = [];
    }
    while (playerTextColors.length < players) {
      playerTextColors.add(Colors.black87);
    }

    List<String>? outColors = prefs.getStringList('playerOutlineColors');
    if (outColors != null && outColors.isNotEmpty) {
      playerOutlineColors = outColors.map((c) => Color(int.parse(c))).toList();
    } else {
      playerOutlineColors = [];
    }
    while (playerOutlineColors.length < players) {
      playerOutlineColors.add(Colors.black);
    }

    List<String>? useOut = prefs.getStringList('playerUseOutline');
    if (useOut != null && useOut.isNotEmpty) {
      playerUseOutline = useOut.map((p) => p == 'true').toList();
    } else {
      playerUseOutline = [];
    }
    while (playerUseOutline.length < players) {
      playerUseOutline.add(false);
    }

    List<String>? partners = prefs.getStringList('hasPartner');
    if (partners != null && partners.isNotEmpty) {
      hasPartner = partners.map((p) => p == 'true').toList();
    } else {
      hasPartner = [];
    }
    while (hasPartner.length < players) {
      hasPartner.add(false);
    }

    List<String>? images = prefs.getStringList('playerImageUrls');
    if (images != null && images.isNotEmpty) {
      playerImageUrls = images;
    } else {
      playerImageUrls = [];
    }
    while (playerImageUrls.length < players) {
      playerImageUrls.add('');
    }

    List<String>? pImages = prefs.getStringList('playerPartnerImageUrls');
    if (pImages != null && pImages.isNotEmpty) {
      playerPartnerImageUrls = pImages;
    } else {
      playerPartnerImageUrls = [];
    }
    while (playerPartnerImageUrls.length < players) {
      playerPartnerImageUrls.add('');
    }
  }

  static List<CounterDefinition> _loadCounterDefinitions() {
    final String? raw = prefs.getString('counterDefinitions');
    if (raw == null) return CounterDefinition.presets();
    try {
      return (jsonDecode(raw) as List)
          .map((e) => CounterDefinition.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return CounterDefinition.presets();
    }
  }

  static List<List<String>?> _loadPlayerCounterIds() {
    final String? raw = prefs.getString('playerCounterIds');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map<List<String>?>(
            (e) => e == null
                ? null
                : (e as List).map((id) => id as String).toList(),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  static List<Shadow> getOutlineShadows(Color color) {
    const double stroke = 2.0;
    return [
      Shadow(offset: const Offset(-stroke, -stroke), color: color),
      Shadow(offset: const Offset(stroke, -stroke), color: color),
      Shadow(offset: const Offset(stroke, stroke), color: color),
      Shadow(offset: const Offset(-stroke, stroke), color: color),
    ];
  }

  static String? get savedGame => prefs.getString('savedGame');
  static Future<void> saveGame(String json) =>
      prefs.setString('savedGame', json);
  static Future<void> clearSavedGame() => prefs.remove('savedGame');
}
