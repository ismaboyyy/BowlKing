import 'package:equatable/equatable.dart';

/// Rotation rates around the phone's axes, in rad/s.
class GyroscopeReading extends Equatable {
  const GyroscopeReading({
    required this.x,
    required this.y,
    required this.z,
    required this.timestamp,
  });

  final double x;
  final double y;
  final double z;
  final DateTime timestamp;

  @override
  List<Object> get props => [x, y, z, timestamp];
}
