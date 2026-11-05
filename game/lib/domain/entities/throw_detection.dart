import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:game/domain/entities/detection_status.dart';
import 'package:game/domain/entities/gyroscope_reading.dart';

/// In rad/s.
const double backswingThreshold = 3.0;

/// In rad/s.
const double forwardThreshold = 5.0;

/// From the backswing peak to the forward peak.
const Duration swingWindow = Duration(milliseconds: 1_200);

const Duration swingTimeout = Duration(milliseconds: 5_000);

/// Longest gap between readings, far above the sampling period.
const Duration readingWindow = Duration(milliseconds: 500);

class ThrowDetection extends Equatable {
  const ThrowDetection({required this.status, this.speed = 0});

  final DetectionStatus status;

  /// Peak turn rate of the forward swing, in rad/s. 0 unless detected.
  final double speed;

  /// The axis comes from the backswing, so a fast wrist turn at release is not
  /// taken for the swing.
  static ThrowDetection evaluateSwing(List<GyroscopeReading> readings) {
    var from = 0;
    while (true) {
      final swing = _findSwing(readings, from: from);
      if (swing == null) {
        return const ThrowDetection(status: DetectionStatus.notDetected);
      }
      if (swing.isThrow) {
        return ThrowDetection(
          status: DetectionStatus.detected,
          speed: swing.forwardPeak,
        );
      }
      from = swing.backswingEnd + 1;
    }
  }

  @override
  List<Object> get props => [status, speed];
}

class _Swing {
  const _Swing({
    required this.backswingEnd,
    required this.backswingPeak,
    required this.forwardPeak,
  });

  final int backswingEnd;
  final double backswingPeak;
  final double forwardPeak;

  bool get isThrow =>
      backswingPeak >= backswingThreshold &&
      forwardPeak >= forwardThreshold &&
      forwardPeak > backswingPeak;
}

_Swing? _findSwing(List<GyroscopeReading> readings, {required int from}) {
  final start = readings.indexWhere(
    (reading) => _magnitudeOf(reading) >= backswingThreshold,
    from,
  );
  if (start == -1) return null;

  final first = readings[start];
  var end = start;
  var (sumX, sumY, sumZ) = (0.0, 0.0, 0.0);
  while (end < readings.length) {
    final reading = readings[end];
    if (reading.x * first.x + reading.y * first.y + reading.z * first.z <= 0) {
      break;
    }
    sumX += reading.x;
    sumY += reading.y;
    sumZ += reading.z;
    end++;
  }
  end--;

  final length = sqrt(sumX * sumX + sumY * sumY + sumZ * sumZ);
  final (axisX, axisY, axisZ) = (
    -sumX / length,
    -sumY / length,
    -sumZ / length,
  );
  double rateOf(GyroscopeReading reading) =>
      reading.x * axisX + reading.y * axisY + reading.z * axisZ;

  var backswingPeak = 0.0;
  var backswingPeakTime = first.timestamp;
  for (var i = start; i <= end; i++) {
    final rate = -rateOf(readings[i]);
    if (rate > backswingPeak) {
      backswingPeak = rate;
      backswingPeakTime = readings[i].timestamp;
    }
  }

  var forwardPeak = 0.0;
  for (var i = end + 1; i < readings.length; i++) {
    final reading = readings[i];
    if (reading.timestamp.difference(backswingPeakTime) > swingWindow) break;
    forwardPeak = max(forwardPeak, rateOf(reading));
  }

  return _Swing(
    backswingEnd: end,
    backswingPeak: backswingPeak,
    forwardPeak: forwardPeak,
  );
}

double _magnitudeOf(GyroscopeReading reading) =>
    sqrt(reading.x * reading.x + reading.y * reading.y + reading.z * reading.z);
