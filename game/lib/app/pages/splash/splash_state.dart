import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/motion_sensor.dart';

sealed class SplashState extends Equatable {
  const SplashState();

  @override
  List<Object> get props => [];
}

class SplashLoading extends SplashState {
  const SplashLoading();
}

class SplashReady extends SplashState {
  const SplashReady();
}

class SplashNoMotionSensor extends SplashState {
  const SplashNoMotionSensor(this.missing);

  final Set<MotionSensor> missing;

  @override
  List<Object> get props => [missing];
}
