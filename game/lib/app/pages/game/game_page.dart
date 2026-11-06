import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/pages/game/game_cubit.dart';
import 'package:game/app/pages/game/game_state.dart';
import 'package:game/app/pages/game/throw_setup_view.dart';
import 'package:game/domain/entities/game_settings.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key, required this.settings});

  final GameSettings settings;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: BlocProvider(
      create: (_) => GameCubit(settings),
      child: BlocSelector<GameCubit, GameState, GameView>(
        selector: (state) => state.view,
        builder: (context, view) => switch (view) {
          GameView.throwSetup => const ThrowSetupView(),
          GameView.swing => const _SwingView(),
        },
      ),
    ),
  );
}

class _SwingView extends StatelessWidget {
  const _SwingView();

  @override
  Widget build(BuildContext context) {
    // TODO: show the swing screen once throw detection exists.
    return const Scaffold();
  }
}
