import 'package:equatable/equatable.dart';

/// Rotation rates around the phone's axes, in rad/s.
class GyroscopeReading extends Equatable {
  const GyroscopeReading({
    required this.x,
    required this.y,
    required this.z,
    required this.timestamp,
    this.aimAngle = 0,
  });

  final double x;
  final double y;
  final double z;
  final DateTime timestamp;
  final double aimAngle;

  GyroscopeReading withAim(double angle) =>
      GyroscopeReading(x: x, y: y, z: z, timestamp: timestamp, aimAngle: angle);

  @override
  List<Object> get props => [x, y, z, timestamp, aimAngle];
}
