import 'package:flutter/material.dart';
import 'package:game/domain/entities/game_settings.dart';

class GamePlaceholderPage extends StatelessWidget {
  const GamePlaceholderPage({super.key, required this.settings});

  final GameSettings settings;

  @override
  Widget build(BuildContext context) {
    // TODO: replace with the throw setup screen using these settings.
    return const Scaffold();
  }
}
