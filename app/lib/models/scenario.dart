import 'analysis.dart';
import 'arguments.dart';
import 'counter_tree.dart';
import 'debate.dart';
import 'strategy.dart';

class ScenarioCreate {
  final String title;
  final String category;
  final String goal;
  final String opponent;
  final String context;
  final String? budget;
  final String timePressure;
  final String relationshipImportance;
  final String negotiationStyle;

  ScenarioCreate({
    required this.title,
    this.category = 'other',
    required this.goal,
    required this.opponent,
    this.context = '',
    this.budget,
    this.timePressure = 'medium',
    this.relationshipImportance = 'medium',
    this.negotiationStyle = 'balanced',
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'category': category,
        'goal': goal,
        'opponent': opponent,
        'context': context,
        if (budget != null) 'budget': budget,
        'time_pressure': timePressure,
        'relationship_importance': relationshipImportance,
        'negotiation_style': negotiationStyle,
      };
}

class Scenario {
  final int id;
  final String title;
  final String category;
  final String goal;
  final String opponent;
  final String context;
  final String? budget;
  final String timePressure;
  final String relationshipImportance;
  final String negotiationStyle;
  final DateTime createdAt;
  final Analysis? analysis;
  final ArgumentSet? arguments;
  final CounterTree? counterTree;
  final StrategySet? strategies;
  final DebatePack? debate;

  Scenario({
    required this.id,
    required this.title,
    required this.category,
    required this.goal,
    required this.opponent,
    required this.context,
    this.budget,
    required this.timePressure,
    required this.relationshipImportance,
    required this.negotiationStyle,
    required this.createdAt,
    this.analysis,
    this.arguments,
    this.counterTree,
    this.strategies,
    this.debate,
  });

  bool get hasAnalysis => analysis != null;
  bool get hasArguments => arguments != null;
  bool get hasCounterTree => counterTree != null;
  bool get hasStrategies => strategies != null;

  Scenario copyWith({
    Analysis? analysis,
    ArgumentSet? arguments,
    CounterTree? counterTree,
    StrategySet? strategies,
    DebatePack? debate,
  }) =>
      Scenario(
        id: id,
        title: title,
        category: category,
        goal: goal,
        opponent: opponent,
        context: context,
        budget: budget,
        timePressure: timePressure,
        relationshipImportance: relationshipImportance,
        negotiationStyle: negotiationStyle,
        createdAt: createdAt,
        analysis: analysis ?? this.analysis,
        arguments: arguments ?? this.arguments,
        counterTree: counterTree ?? this.counterTree,
        strategies: strategies ?? this.strategies,
        debate: debate ?? this.debate,
      );

  factory Scenario.fromJson(Map<String, dynamic> json) => Scenario(
        id: json['id'] as int,
        title: json['title'] as String? ?? '',
        category: json['category'] as String? ?? 'other',
        goal: json['goal'] as String? ?? '',
        opponent: json['opponent'] as String? ?? '',
        context: json['context'] as String? ?? '',
        budget: json['budget'] as String?,
        timePressure: json['time_pressure'] as String? ?? 'medium',
        relationshipImportance:
            json['relationship_importance'] as String? ?? 'medium',
        negotiationStyle: json['negotiation_style'] as String? ?? 'balanced',
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
            DateTime.now(),
        analysis: json['analysis_json'] != null
            ? Analysis.fromJson(json['analysis_json'] as Map<String, dynamic>)
            : null,
        arguments: json['arguments_json'] != null
            ? ArgumentSet.fromJson(
                json['arguments_json'] as Map<String, dynamic>)
            : null,
        counterTree: json['counter_tree_json'] != null
            ? CounterTree.fromJson(
                json['counter_tree_json'] as Map<String, dynamic>)
            : null,
        strategies: json['strategies_json'] != null
            ? StrategySet.fromJson(
                json['strategies_json'] as Map<String, dynamic>)
            : null,
        debate: json['debate_json'] != null
            ? DebatePack.fromJson(json['debate_json'] as Map<String, dynamic>)
            : null,
      );
}
