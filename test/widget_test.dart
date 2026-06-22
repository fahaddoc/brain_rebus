import 'package:brain_rebus/app.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home screen shows title and continue button', (tester) async {
    await tester.pumpWidget(
      TickerMode(
        enabled: false,
        child: const ProviderScope(
          child: BrainRebusApp(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Brain Rebus'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Daily Puzzle (Coming Soon)'), findsOneWidget);
  });
}
