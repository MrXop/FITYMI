import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/screens/setup_screen.dart';

void main() {
  testWidgets('Setup shows Players and Categories sections', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SetupScreen())),
    );
    expect(find.textContaining('Players'), findsOneWidget);
    expect(find.textContaining('Categories'), findsOneWidget);
  });

  testWidgets('Start Game button is disabled with fewer than 3 players', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: SetupScreen())),
    );
    final btn = tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Start Game ▶'));
    expect(btn.onPressed, isNull);
  });
}
