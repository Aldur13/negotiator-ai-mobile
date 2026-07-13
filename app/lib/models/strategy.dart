class Strategy {
  final String name;
  final String description;
  final String whenToUse;
  final String example;
  final int fitScore;

  Strategy({
    required this.name,
    required this.description,
    required this.whenToUse,
    required this.example,
    required this.fitScore,
  });

  factory Strategy.fromJson(Map<String, dynamic> json) => Strategy(
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        whenToUse: json['when_to_use'] as String? ?? '',
        example: json['example'] as String? ?? '',
        fitScore: (json['fit_score'] as num?)?.toInt() ?? 0,
      );
}

class StrategySet {
  final List<Strategy> strategies;

  StrategySet({required this.strategies});

  factory StrategySet.fromJson(Map<String, dynamic> json) => StrategySet(
        strategies: (json['strategies'] as List? ?? [])
            .map((e) => Strategy.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
