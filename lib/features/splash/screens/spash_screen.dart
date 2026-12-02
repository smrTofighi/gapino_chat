import 'package:flutter/material.dart';
import 'package:gapino_chat/gen/assets.gen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App icon or logo.
            Image.asset(Assets.icons.logo.path, width: 120, height: 120),
            const SizedBox(height: 24),
            Text(
              'گپینو',
              style: TextStyle(
                fontSize: 40,
                fontFamily: 'PlusJakartaSans',
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
            const SizedBox(height: 48),
            // Loading indicator at the bottom of the screen.
            CircularProgressIndicator(
              color: Theme.of(context).colorScheme.onPrimary,
              strokeWidth: 3,
            ),
          ],
        ),
      ),
    );
  }
}
