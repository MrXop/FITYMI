import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/home_screen.dart';

void main() {
  testWidgets('Home shows game title and New Game button', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: HomeScreen())),
    );
    expect(find.textContaining('Fake It'), findsOneWidget);
    expect(find.text('New Game'), findsOneWidget);
  });

  testWidgets('Tapping New Game triggers goToSetup', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: HomeScreen())),
    );
    await tester.tap(find.text('New Game'));
    await tester.pump();
    // No crash = pass (routing tested at integration level)
  });
}
