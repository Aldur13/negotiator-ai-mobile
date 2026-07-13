import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:negotiator_ai/main.dart';

void main() {
  testWidgets('App boots to onboarding when no backend URL is configured',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: NegotiatorApp()));
    await tester.pump();

    expect(find.text('Connect to Negotiator AI'), findsOneWidget);
  });
}
