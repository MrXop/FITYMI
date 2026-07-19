import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cta_button.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: -40, right: -40,
              child: Container(
                width: 180, height: 180,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [Color(0xFFFFD9B7), Colors.transparent]),
                ),
              ),
            ),
            Positioned(
              bottom: -30, left: -30,
              child: Container(
                width: 150, height: 150,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [Color(0xFFC8E6C9), Colors.transparent]),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🕵️', style: TextStyle(fontSize: 72)),
                  const SizedBox(height: 16),
                  Text(
                    'Fake It Till\nYou Make It',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: kColorTextDark,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'The party bluffing game',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: kColorTextMid),
                  ),
                  const SizedBox(height: 48),
                  CtaButton(
                    label: 'New Game',
                    onPressed: () => ref.read(gameProvider.notifier).goToSetup(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
