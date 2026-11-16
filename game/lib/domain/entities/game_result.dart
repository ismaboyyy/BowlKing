import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/scorecard.dart';

class GameResult extends Equatable {
  const GameResult({
    required this.settings,
    required this.scorecard,
    required this.finalScore,
  });

  final GameSettings settings;
  final Scorecard scorecard;
  final int finalScore;

  @override
  List<Object> get props => [settings, scorecard, finalScore];
}
