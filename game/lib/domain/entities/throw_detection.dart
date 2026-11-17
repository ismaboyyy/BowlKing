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

const Duration peakSettleWindow = Duration(milliseconds: 80);
const Duration peakCaptureWindow = Duration(milliseconds: 300);
const double _peakDropRatio = 0.9;

const Duration gyroscopeStartupWindow = Duration(milliseconds: 3_000);

/// Longest gap between readings, far above the sampling period.
const Duration readingWindow = Duration(milliseconds: 500);

class ThrowDetection extends Equatable {
  const ThrowDetection({
    required this.status,
    this.speed = 0,
    this.wobble = 0,
    this.aimAngle = 0,
  });

  final DetectionStatus status;

  /// Peak turn rate of the forward swing, in rad/s. 0 unless detected.
  final double speed;

  /// How far the phone turns off the swing axis during the forward swing, in
  /// radians.
  final double wobble;
  final double aimAngle;

  /// The axis comes from the backswing, so a fast wrist turn at release is not
  /// taken for the swing.
  /// Incomplete recordings wait for the forward peak to settle.
  static ThrowDetection evaluateSwing(
    List<GyroscopeReading> readings, {
    bool isComplete = true,
  }) {
    var from = 0;
    while (true) {
      final swing = _findSwing(readings, from: from);
      if (swing == null) {
        return const ThrowDetection(status: DetectionStatus.notDetected);
      }
      if (swing.isThrow) {
        if (!isComplete && !swing.settled) {
          return const ThrowDetection(status: DetectionStatus.notDetected);
        }
        return ThrowDetection(
          status: DetectionStatus.detected,
          speed: swing.forwardPeak,
          wobble: swing.wobble,
          aimAngle: swing.aimAngle,
        );
      }
      from = swing.backswingEnd + 1;
    }
  }

  @override
  List<Object> get props => [status, speed, wobble, aimAngle];
}

class _Swing {
  const _Swing({
    required this.backswingEnd,
    required this.backswingPeak,
    required this.forwardPeak,
    required this.wobble,
    required this.settled,
    required this.aimAngle,
  });

  final int backswingEnd;
  final double backswingPeak;
  final double forwardPeak;
  final double wobble;
  final bool settled;
  final double aimAngle;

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

  final forward = _measureForward(
    readings,
    from: end + 1,
    axis: (axisX, axisY, axisZ),
    backswingPeak: backswingPeak,
    backswingPeakTime: backswingPeakTime,
  );
  return _Swing(
    backswingEnd: end,
    backswingPeak: backswingPeak,
    forwardPeak: forward.peak,
    wobble: forward.wobble,
    settled: forward.settled,
    aimAngle: forward.aimAngle,
  );
}

({double peak, double wobble, bool settled, double aimAngle}) _measureForward(
  List<GyroscopeReading> readings, {
  required int from,
  required (double, double, double) axis,
  required double backswingPeak,
  required DateTime backswingPeakTime,
}) {
  final (axisX, axisY, axisZ) = axis;
  var forwardPeak = 0.0;
  var aimAngle = 0.0;
  DateTime? detectedAt;
  DateTime? fallingSince;
  var settled = false;
  var (offX, offY, offZ) = (0.0, 0.0, 0.0);
  for (var i = from; i < readings.length; i++) {
    final reading = readings[i];
    if (reading.timestamp.difference(backswingPeakTime) > swingWindow) {
      settled = true;
      break;
    }
    final rate = reading.x * axisX + reading.y * axisY + reading.z * axisZ;
    if (rate > forwardPeak) {
      forwardPeak = rate;
      aimAngle = reading.aimAngle;
      fallingSince = null;
    }
    final seconds =
        reading.timestamp.difference(readings[i - 1].timestamp).inMicroseconds /
        Duration.microsecondsPerSecond;
    offX += (reading.x - rate * axisX) * seconds;
    offY += (reading.y - rate * axisY) * seconds;
    offZ += (reading.z - rate * axisZ) * seconds;
    if (forwardPeak < forwardThreshold || forwardPeak <= backswingPeak) {
      continue;
    }
    detectedAt ??= reading.timestamp;
    if (rate <= forwardPeak * _peakDropRatio) {
      fallingSince ??= reading.timestamp;
    } else {
      fallingSince = null;
    }
    settled =
        (fallingSince != null &&
            reading.timestamp.difference(fallingSince) >= peakSettleWindow) ||
        reading.timestamp.difference(detectedAt) >= peakCaptureWindow;
    if (settled) break;
  }

  return (
    peak: forwardPeak,
    wobble: sqrt(offX * offX + offY * offY + offZ * offZ),
    settled: settled,
    aimAngle: aimAngle,
  );
}

double _magnitudeOf(GyroscopeReading reading) =>
    sqrt(reading.x * reading.x + reading.y * reading.y + reading.z * reading.z);
