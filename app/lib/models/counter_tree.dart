class CounterFollowup {
  final String counter;
  final String response;

  CounterFollowup({required this.counter, required this.response});

  factory CounterFollowup.fromJson(Map<String, dynamic> json) =>
      CounterFollowup(
        counter: json['counter'] as String? ?? '',
        response: json['response'] as String? ?? '',
      );
}

class CounterExchange {
  final String counter;
  final String response;
  final List<CounterFollowup> followups;

  CounterExchange({
    required this.counter,
    required this.response,
    required this.followups,
  });

  factory CounterExchange.fromJson(Map<String, dynamic> json) =>
      CounterExchange(
        counter: json['counter'] as String? ?? '',
        response: json['response'] as String? ?? '',
        followups: (json['followups'] as List? ?? [])
            .map((e) => CounterFollowup.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class CounterBranch {
  final String argument;
  final List<CounterExchange> exchanges;

  CounterBranch({required this.argument, required this.exchanges});

  factory CounterBranch.fromJson(Map<String, dynamic> json) => CounterBranch(
        argument: json['argument'] as String? ?? '',
        exchanges: (json['exchanges'] as List? ?? [])
            .map((e) => CounterExchange.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class CounterTree {
  final List<CounterBranch> branches;

  CounterTree({required this.branches});

  factory CounterTree.fromJson(Map<String, dynamic> json) => CounterTree(
        branches: (json['branches'] as List? ?? [])
            .map((e) => CounterBranch.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
