import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game/app/pages/game/game_placeholder_page.dart';
import 'package:game/app/pages/home/home_cubit.dart';
import 'package:game/app/pages/home/home_header.dart';
import 'package:game/app/pages/home/home_logo.dart';
import 'package:game/app/pages/home/home_settings_card.dart';
import 'package:game/app/pages/home/home_state.dart';
import 'package:game/app/theme/home_sizes.dart';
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
        MaterialPageRoute(
          builder: (_) => GamePlaceholderPage(settings: state.settings),
        ),
      );
      if (context.mounted) context.read<HomeCubit>().returnHome();
    },
    child: const Scaffold(
      body: SkyBackground(child: SafeArea(child: _HomeLayout())),
    ),
  );
}

class _HomeLayout extends StatelessWidget {
  const _HomeLayout();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final height = max(constraints.maxHeight, HomeSizes.minHeight);
      final width = constraints.maxWidth * height / constraints.maxHeight;
      return FittedBox(
        child: SizedBox(
          width: width,
          height: height,
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) =>
                _HomeScene(height: height, width: width, state: state),
          ),
        ),
      );
    },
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
      Positioned(
        top: height * HomeSizes.laneTop,
        left: width * (1 - HomeSizes.laneWidth) / 2,
        width: width * HomeSizes.laneWidth,
        height: height * HomeSizes.laneHeight,
        child: LaneView(
          pins: PinLayout(state.settings.pinCount),
          laneGuides: state.settings.laneGuides,
        ),
      ),
      Positioned(
        top: HomeSizes.pagePadding,
        left: HomeSizes.pagePadding,
        right: HomeSizes.pagePadding,
        child: HomeHeader(highScore: state.highScore),
      ),
      Positioned(
        top: height * HomeSizes.logoTop,
        left: HomeSizes.pagePadding,
        right: HomeSizes.pagePadding,
        height: height * HomeSizes.logoHeight,
        child: const HomeLogo(),
      ),
      Positioned(
        bottom: HomeSizes.pagePadding,
        left: HomeSizes.pagePadding,
        right: HomeSizes.pagePadding,
        child: HomeSettingsCard(state: state),
      ),
    ],
  );
}
