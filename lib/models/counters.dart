class Counter {
  int amount;
  Counter() : amount = 0;
}

class LethalCounter extends Counter {
  int lethalAmount;
  LethalCounter(this.lethalAmount);

  bool isLethal() {
    if (amount < lethalAmount) {
      return false;
    }
    return true;
  }
}

class PairCounter extends Counter {
  List<int> amounts;
  PairCounter() : amounts = [0, 0];
}

class ToggleCounter extends Counter {
  bool enabled;
  ToggleCounter(this.enabled);
}

enum CounterType { standard, lethal, pair, toggle }

extension CounterTypeInfo on CounterType {
  String get label => switch (this) {
    CounterType.standard => 'Number',
    CounterType.lethal => 'Lethal',
    CounterType.pair => 'Per commander',
    CounterType.toggle => 'Toggle',
  };
}

class CounterDefinition {
  final String id;
  final String name;
  final CounterType type;
  final String icon;
  final int lethalAmount;

  final bool exclusive;
  final bool isDefault;

  const CounterDefinition({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    this.lethalAmount = 10,
    this.exclusive = false,
    this.isDefault = false,
  });

  static String newId() => 'custom_${DateTime.now().microsecondsSinceEpoch}';

  static List<CounterDefinition> presets() => [
    const CounterDefinition(
      id: 'poison',
      name: 'Poison',
      type: CounterType.lethal,
      icon: 'phi',
      lethalAmount: 10,
      isDefault: true,
    ),
    const CounterDefinition(
      id: 'energy',
      name: 'Energy',
      type: CounterType.standard,
      icon: 'bolt',
      isDefault: true,
    ),
    const CounterDefinition(
      id: 'commanderTax',
      name: 'C. Tax',
      type: CounterType.pair,
      icon: 'shield',
      isDefault: true,
    ),
    const CounterDefinition(
      id: 'monarch',
      name: 'Monarch',
      type: CounterType.toggle,
      icon: 'crown',
      exclusive: true,
      isDefault: true,
    ),
    const CounterDefinition(
      id: 'initiative',
      name: 'Initiative',
      type: CounterType.toggle,
      icon: 'd20',
      exclusive: true,
    ),
    const CounterDefinition(
      id: 'citysBlessing',
      name: "City's Blessing",
      type: CounterType.toggle,
      icon: 'city',
    ),
    const CounterDefinition(
      id: 'experience',
      name: 'Experience',
      type: CounterType.standard,
      icon: 'xp',
    ),
    const CounterDefinition(
      id: 'rad',
      name: 'Rad',
      type: CounterType.standard,
      icon: 'radioactive',
    ),
    const CounterDefinition(
      id: 'speed',
      name: 'Speed',
      type: CounterType.standard,
      icon: 'speed',
    ),
    const CounterDefinition(
      id: 'ring',
      name: 'The Ring',
      type: CounterType.standard,
      icon: 'ring',
    ),
  ];

  Counter createCounter() => switch (type) {
    CounterType.standard => Counter(),
    CounterType.lethal => LethalCounter(lethalAmount),
    CounterType.pair => PairCounter(),
    CounterType.toggle => ToggleCounter(false),
  };

  bool matches(Counter counter) => switch (type) {
    CounterType.lethal => counter is LethalCounter,
    CounterType.pair => counter is PairCounter,
    CounterType.toggle => counter is ToggleCounter,
    CounterType.standard =>
      counter is! LethalCounter &&
          counter is! PairCounter &&
          counter is! ToggleCounter,
  };

  CounterDefinition copyWith({
    String? name,
    CounterType? type,
    String? icon,
    int? lethalAmount,
    bool? exclusive,
    bool? isDefault,
  }) => CounterDefinition(
    id: id,
    name: name ?? this.name,
    type: type ?? this.type,
    icon: icon ?? this.icon,
    lethalAmount: lethalAmount ?? this.lethalAmount,
    exclusive: exclusive ?? this.exclusive,
    isDefault: isDefault ?? this.isDefault,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'icon': icon,
    'lethalAmount': lethalAmount,
    'exclusive': exclusive,
    'isDefault': isDefault,
  };

  factory CounterDefinition.fromJson(Map<String, dynamic> json) =>
      CounterDefinition(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        type: CounterType.values.firstWhere(
          (t) => t.name == json['type'],
          orElse: () => CounterType.standard,
        ),
        icon: json['icon'] as String? ?? '',
        lethalAmount: (json['lethalAmount'] as num?)?.toInt() ?? 10,
        exclusive: json['exclusive'] as bool? ?? false,
        isDefault: json['isDefault'] as bool? ?? false,
      );
}

class PlayerCounters {
  final Map<String, Counter> activeCounters = {};

  /// Taken off the player's counter board, but still shown on the life total.
  /// A player can stop interacting with poison once the threat is gone without
  /// wiping a count that still matters.
  final Map<String, Counter> retainedCounters = {};

  PlayerCounters(List<CounterDefinition> defaults) {
    for (final def in defaults) {
      add(def);
    }
  }

  bool isActive(String id) => activeCounters.containsKey(id);

  Counter? lookup(String id) => activeCounters[id] ?? retainedCounters[id];

  void add(CounterDefinition def) {
    if (activeCounters.containsKey(def.id)) return;
    final Counter? retained = retainedCounters.remove(def.id);
    if (retained != null && def.matches(retained)) {
      if (retained is LethalCounter) {
        retained.lethalAmount = def.lethalAmount;
      }
      activeCounters[def.id] = retained;
      return;
    }
    activeCounters[def.id] = def.createCounter();
  }

  void remove(String id) {
    final Counter? counter = activeCounters.remove(id);
    if (counter != null && _shouldRetain(counter)) {
      retainedCounters[id] = counter;
    } else {
      retainedCounters.remove(id);
    }
  }

  void setToggleEnabled(String id, bool enabled) {
    final Counter? active = activeCounters[id];
    if (active is ToggleCounter) {
      active.enabled = enabled;
      return;
    }
    final Counter? retained = retainedCounters[id];
    if (retained is ToggleCounter) {
      retained.enabled = enabled;
      pruneRetained(id);
    }
  }

  void pruneRetained(String id) {
    final Counter? counter = retainedCounters[id];
    if (counter != null && !_shouldRetain(counter)) {
      retainedCounters.remove(id);
    }
  }

  bool _shouldRetain(Counter counter) {
    if (counter is ToggleCounter) return counter.enabled;
    if (counter is PairCounter) {
      return counter.amounts.any((amount) => amount > 0);
    }
    return counter.amount > 0;
  }

  void sync(List<CounterDefinition> library) {
    final byId = {for (final def in library) def.id: def};
    activeCounters.removeWhere((id, _) => !byId.containsKey(id));
    for (final id in activeCounters.keys.toList()) {
      final def = byId[id]!;
      final counter = activeCounters[id]!;
      if (!def.matches(counter)) {
        activeCounters[id] = def.createCounter();
      } else if (counter is LethalCounter) {
        counter.lethalAmount = def.lethalAmount;
      }
    }

    retainedCounters.removeWhere(
      (id, _) => !byId.containsKey(id) || activeCounters.containsKey(id),
    );
    for (final id in retainedCounters.keys.toList()) {
      final def = byId[id]!;
      final counter = retainedCounters[id]!;
      if (!def.matches(counter)) {
        retainedCounters.remove(id);
      } else if (counter is LethalCounter) {
        counter.lethalAmount = def.lethalAmount;
      }
    }
    retainedCounters.removeWhere((_, counter) => !_shouldRetain(counter));
  }

  Iterable<Counter> get _allCounters sync* {
    yield* activeCounters.values;
    yield* retainedCounters.values;
  }

  bool isLethal() {
    for (var counter in _allCounters) {
      if (counter is LethalCounter && counter.isLethal()) {
        return true;
      }
    }
    return false;
  }

  int get lethalTotal => _allCounters.whereType<LethalCounter>().fold(
    0,
    (sum, c) => sum + c.amount,
  );

  void reset(List<CounterDefinition> defaults) {
    activeCounters.clear();
    retainedCounters.clear();
    for (final def in defaults) {
      add(def);
    }
  }

  Map<String, dynamic> toJson() => _encode(activeCounters);

  Map<String, dynamic> retainedToJson() => _encode(retainedCounters);

  Map<String, dynamic> _encode(Map<String, Counter> counters) => counters.map(
    (id, counter) => MapEntry(id, switch (counter) {
      PairCounter c => c.amounts,
      ToggleCounter c => c.enabled,
      _ => counter.amount,
    }),
  );

  void loadFromJson(
    Map<String, dynamic>? json,
    List<CounterDefinition> library,
  ) {
    _loadInto(activeCounters, json, library);
  }

  void loadRetainedFromJson(
    Map<String, dynamic>? json,
    List<CounterDefinition> library,
  ) {
    _loadInto(retainedCounters, json, library);
    retainedCounters.removeWhere(
      (id, counter) =>
          activeCounters.containsKey(id) || !_shouldRetain(counter),
    );
  }

  void _loadInto(
    Map<String, Counter> target,
    Map<String, dynamic>? json,
    List<CounterDefinition> library,
  ) {
    target.clear();
    if (json == null) return;
    final byId = {for (final def in library) def.id: def};
    json.forEach((id, value) {
      final def = byId[id];
      if (def == null) return;
      final counter = def.createCounter();
      if (counter is PairCounter && value is List) {
        final values = value.map((v) => (v as num).toInt()).toList();
        counter.amounts = [
          values.isNotEmpty ? values[0] : 0,
          values.length > 1 ? values[1] : 0,
        ];
      } else if (counter is ToggleCounter && value is bool) {
        counter.enabled = value;
      } else if (value is num &&
          counter is! PairCounter &&
          counter is! ToggleCounter) {
        counter.amount = value.toInt();
      }
      target[id] = counter;
    });
  }
}
