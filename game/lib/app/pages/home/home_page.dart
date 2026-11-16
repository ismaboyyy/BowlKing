import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/pages/game/game_page.dart';
import 'package:game/app/pages/home/home_cubit.dart';
import 'package:game/app/pages/home/home_header.dart';
import 'package:game/app/pages/home/home_logo.dart';
import 'package:game/app/pages/home/home_settings_card.dart';
import 'package:game/app/pages/home/home_state.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/fit_screen.dart';
import 'package:game/app/widgets/lane_slot.dart';
import 'package:game/app/widgets/lane_view.dart';
import 'package:game/app/widgets/sky_background.dart';
import 'package:game/domain/entities/pin_layout.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => BlocListener<HomeCubit, HomeState>(
    listenWhen: (previous, current) =>
        !previous.gameStarted && current.gameStarted,
    listener: (context, state) async {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => GamePage(settings: state.settings)),
      );
      if (!context.mounted) return;
      final cubit = context.read<HomeCubit>();
      cubit.returnHome();
      await cubit.load();
    },
    child: const Scaffold(
      body: SkyBackground(child: SafeArea(bottom: false, child: _HomeLayout())),
    ),
  );
}

class _HomeLayout extends StatelessWidget {
  const _HomeLayout();

  @override
  Widget build(BuildContext context) => FitScreen(
    minHeight: HomeSizes.minHeight,
    builder: (context, size) => BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) =>
          _HomeScene(height: size.height, width: size.width, state: state),
    ),
  );
}

class _HomeScene extends StatelessWidget {
  const _HomeScene({
    required this.height,
    required this.width,
    required this.state,
  });

  final double height;
  final double width;
  final HomeState state;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // Lane with the pins below the title, showing the settings, running on to
      // the bottom of the screen behind the card
      LaneSlot(
        top: height * HomeSizes.laneTop,
        child: LaneView(
          pins: PinLayout(state.settings.pinCount).spots,
          bumpers: state.settings.bumpers,
        ),
      ),
      // Top bar with the high score and the language switch
      Positioned(
        top: HomeSizes.pagePadding,
        left: HomeSizes.pagePadding,
        right: HomeSizes.pagePadding,
        child: HomeHeader(highScore: state.highScore),
      ),
      // Game logo above the lane, popping in then swaying
      Positioned(
        top: height * HomeSizes.logoTop,
        left: HomeSizes.pagePadding,
        right: HomeSizes.pagePadding,
        height: height * HomeSizes.logoHeight,
        child: const HomeLogo(),
      ),
      // Bottom card where the player sets up the game and starts it
      Positioned(
        bottom: HomeSizes.pagePadding + MediaQuery.paddingOf(context).bottom,
        left: HomeSizes.pagePadding,
        right: HomeSizes.pagePadding,
        child: HomeSettingsCard(state: state),
      ),
    ],
  );
}
