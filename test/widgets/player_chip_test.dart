import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/widgets/player_chip.dart';

void main() {
  testWidgets('PlayerChip shows player name', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PlayerChip(
          name: 'Sofia',
          color: const Color(0xFFFFE0CC),
          textColor: const Color(0xFF7A4030),
          onRemove: () {},
        ),
      ),
    ));
    expect(find.text('Sofia'), findsOneWidget);
  });

  testWidgets('PlayerChip calls onRemove when tapped', (tester) async {
    var removed = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PlayerChip(
          name: 'Sofia',
          color: const Color(0xFFFFE0CC),
          textColor: const Color(0xFF7A4030),
          onRemove: () => removed = true,
        ),
      ),
    ));
    await tester.tap(find.byIcon(Icons.close));
    expect(removed, true);
  });
}
