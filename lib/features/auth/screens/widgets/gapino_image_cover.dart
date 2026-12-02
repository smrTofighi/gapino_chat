import 'package:flutter/material.dart';
import 'package:gapino_chat/core/value/colors.dart';
import 'package:gapino_chat/gen/assets.gen.dart';

class GapinoImageCover extends StatelessWidget {
  const GapinoImageCover({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 111,
          height: 111,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                AppColors.secondary,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(4), // Border thickness.
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.surface,
            ),
            padding: const EdgeInsets.all(4),
            child: ClipOval(child: Image.asset(Assets.icons.logo.path)),
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: Card(
            color: const Color.fromARGB(255, 2, 124, 8),
            shape: const CircleBorder(), // Make the lightning icon circular.
            child: const Padding(
              padding: EdgeInsets.all(2.0),
              child: Icon(Icons.bolt_rounded, color: Colors.white, size: 20),
            ),
          ),
        ),
      ],
    );
  }
}
