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
      icon: 'dungeon',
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

  PlayerCounters(List<CounterDefinition> defaults) {
    for (final def in defaults) {
      add(def);
    }
  }

  bool isActive(String id) => activeCounters.containsKey(id);

  void add(CounterDefinition def) {
    activeCounters.putIfAbsent(def.id, def.createCounter);
  }

  void remove(String id) {
    activeCounters.remove(id);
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
  }

  bool isLethal() {
    for (var counter in activeCounters.values) {
      if (counter is LethalCounter && counter.isLethal()) {
        return true;
      }
    }
    return false;
  }

  int get lethalTotal => activeCounters.values
      .whereType<LethalCounter>()
      .fold(0, (sum, c) => sum + c.amount);

  void reset(List<CounterDefinition> defaults) {
    activeCounters.clear();
    for (final def in defaults) {
      add(def);
    }
  }

  Map<String, dynamic> toJson() => activeCounters.map(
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
    if (json == null) return;
    final byId = {for (final def in library) def.id: def};
    activeCounters.clear();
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
      activeCounters[id] = counter;
    });
  }
}
