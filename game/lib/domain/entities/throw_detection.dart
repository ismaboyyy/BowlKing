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

/// How much of the turn around the forward peak goes backwards in a swing that
/// does not count.
const double _backwardsShare = 0.5;

/// Readings on each side of the forward peak that tell its direction.
const int _peakNeighbors = 2;

const Duration sensorStartupWindow = Duration(milliseconds: 3_000);

/// Longest gap between readings, far above the sampling period.
const Duration readingWindow = Duration(milliseconds: 500);

class ThrowDetection extends Equatable {
  const ThrowDetection({
    required this.status,
    this.speed = 0,
    this.aimAngle = 0,
  });

  final DetectionStatus status;

  /// Peak turn rate of the forward swing, in rad/s. 0 unless detected.
  final double speed;
  final double aimAngle;

  /// The axis comes from the backswing, so a fast wrist turn at release is not
  /// taken for the swing.
  /// Incomplete recordings wait for the forward peak to settle.
  static ThrowDetection evaluateSwing(
    List<GyroscopeReading> readings, {
    bool isComplete = true,
  }) {
    final swing = _findThrow(readings);
    if (swing == null || (!isComplete && !swing.settled)) {
      return const ThrowDetection(status: DetectionStatus.notDetected);
    }
    return ThrowDetection(
      status: DetectionStatus.detected,
      speed: swing.forwardPeak,
      aimAngle: swing.aimAngle,
    );
  }

  /// The forward peak so far of the swing [evaluateSwing] counts as a throw,
  /// in rad/s. It stays 0 until the forward swing is strong enough, so it only
  /// moves for a throw that will be detected, and it only grows after that.
  static double liveSpeed(List<GyroscopeReading> readings) =>
      _findThrow(readings)?.forwardPeak ?? 0;

  /// Only measures the part of the gesture captured by the throw detector.
  static ({double backswingDegrees, double followThroughDegrees})?
  measureFollowThrough(List<GyroscopeReading> readings) {
    final swing = _findThrow(readings);
    if (swing == null) return null;
    return (
      backswingDegrees: _measureAngle(
        readings,
        swing.backswingStart,
        swing.backswingEnd,
        swing.axis,
        -1,
      ),
      followThroughDegrees: _measureAngle(
        readings,
        swing.forwardPeakIndex,
        swing.forwardEnd,
        swing.axis,
        1,
      ),
    );
  }

  @override
  List<Object> get props => [status, speed, aimAngle];
}

class _Swing {
  const _Swing({
    required this.backswingStart,
    required this.backswingEnd,
    required this.backswingPeak,
    required this.forwardPeak,
    required this.settled,
    required this.aimAngle,
    required this.axis,
    required this.forwardPeakIndex,
    required this.forwardEnd,
    required this.goesBackwards,
  });

  final bool goesBackwards;
  final int backswingStart;
  final int backswingEnd;
  final double backswingPeak;
  final double forwardPeak;
  final bool settled;
  final double aimAngle;
  final (double, double, double) axis;
  final int forwardPeakIndex;
  final int forwardEnd;

  bool get isThrow =>
      backswingPeak >= backswingThreshold &&
      forwardPeak >= forwardThreshold &&
      forwardPeak > backswingPeak &&
      !goesBackwards;
}

/// The first swing that counts as a throw.
_Swing? _findThrow(List<GyroscopeReading> readings) {
  var from = 0;
  while (true) {
    final swing = _findSwing(readings, from: from);
    if (swing == null || swing.isThrow) return swing;
    from = swing.backswingEnd + 1;
  }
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
    backswingStart: start,
    backswingEnd: end,
    backswingPeak: backswingPeak,
    forwardPeak: forward.peak,
    settled: forward.settled,
    aimAngle: forward.aimAngle,
    axis: (axisX, axisY, axisZ),
    forwardPeakIndex: forward.peakIndex,
    forwardEnd: forward.end,
    goesBackwards: _leansBackwards(
      readings,
      from: max(end + 1, forward.peakIndex - _peakNeighbors),
      to: min(readings.length, forward.peakIndex + _peakNeighbors + 1),
    ),
  );
}

bool _leansBackwards(
  List<GyroscopeReading> readings, {
  required int from,
  required int to,
}) {
  var side = 0.0;
  var total = 0.0;
  for (var i = from; i < to; i++) {
    side += readings[i].side;
    total += _magnitudeOf(readings[i]);
  }
  return side < -_backwardsShare * total;
}

({double peak, bool settled, double aimAngle, int peakIndex, int end})
_measureForward(
  List<GyroscopeReading> readings, {
  required int from,
  required (double, double, double) axis,
  required double backswingPeak,
  required DateTime backswingPeakTime,
}) {
  final (axisX, axisY, axisZ) = axis;
  var forwardPeak = 0.0;
  var peakIndex = from;
  var end = from - 1;
  var aimAngle = 0.0;
  DateTime? detectedAt;
  DateTime? fallingSince;
  var settled = false;
  for (var i = from; i < readings.length; i++) {
    final reading = readings[i];
    if (reading.timestamp.difference(backswingPeakTime) > swingWindow) {
      settled = true;
      break;
    }
    end = i;
    final rate = reading.x * axisX + reading.y * axisY + reading.z * axisZ;
    if (rate > forwardPeak) {
      forwardPeak = rate;
      peakIndex = i;
      aimAngle = reading.aimAngle;
      fallingSince = null;
    }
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
    settled: settled,
    aimAngle: aimAngle,
    peakIndex: peakIndex,
    end: end,
  );
}

double _measureAngle(
  List<GyroscopeReading> readings,
  int start,
  int end,
  (double, double, double) axis,
  int direction,
) {
  double rateOf(GyroscopeReading reading) => max(
    0.0,
    direction *
        (reading.x * axis.$1 + reading.y * axis.$2 + reading.z * axis.$3),
  );
  var radians = 0.0;
  for (var i = start + 1; i <= end; i++) {
    final previous = readings[i - 1];
    final current = readings[i];
    final elapsed = current.timestamp.difference(previous.timestamp);
    if (elapsed <= Duration.zero) continue;
    radians +=
        (rateOf(previous) + rateOf(current)) /
        2 *
        elapsed.inMicroseconds /
        Duration.microsecondsPerSecond;
  }
  return radians * 180 / pi;
}

double _magnitudeOf(GyroscopeReading reading) =>
    sqrt(reading.x * reading.x + reading.y * reading.y + reading.z * reading.z);
