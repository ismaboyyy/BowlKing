import 'dart:math';

import 'package:game/domain/entities/gyroscope_reading.dart';

const double maxAimAngle = pi / 6;
const double _minimumRotation = 1e-9;

/// Tracks heading around the initial vertical while allowing the arm to swing.
class ThrowAim {
  ThrowAim(({double x, double y, double z}) gravity) {
    final length = sqrt(
      gravity.x * gravity.x + gravity.y * gravity.y + gravity.z * gravity.z,
    );
    if (!length.isFinite || length == 0) {
      throw ArgumentError('Invalid gravity reference');
    }
    _up = (gravity.x / length, gravity.y / length, gravity.z / length);
  }

  late final (double, double, double) _up;
  DateTime? _previous;
  double _w = 1;
  double _x = 0;
  double _y = 0;
  double _z = 0;
  double _angle = 0;

  double add(GyroscopeReading reading) {
    final previous = _previous;
    if (previous != null && !reading.timestamp.isAfter(previous)) return _angle;
    _previous = reading.timestamp;
    if (previous == null) return _angle;
    final elapsed =
        reading.timestamp.difference(previous).inMicroseconds /
        Duration.microsecondsPerSecond;
    final rate = sqrt(
      reading.x * reading.x + reading.y * reading.y + reading.z * reading.z,
    );
    if (!rate.isFinite || rate < _minimumRotation) return _angle;
    final half = rate * elapsed / 2;
    final scale = sin(half) / rate;
    final (w, x, y, z) = (
      cos(half),
      reading.x * scale,
      reading.y * scale,
      reading.z * scale,
    );
    final nextW = _w * w - _x * x - _y * y - _z * z;
    final nextX = _w * x + _x * w + _y * z - _z * y;
    final nextY = _w * y - _x * z + _y * w + _z * x;
    final nextZ = _w * z + _x * y - _y * x + _z * w;
    final length = sqrt(
      nextW * nextW + nextX * nextX + nextY * nextY + nextZ * nextZ,
    );
    _w = nextW / length;
    _x = nextX / length;
    _y = nextY / length;
    _z = nextZ / length;
    final twist = _x * _up.$1 + _y * _up.$2 + _z * _up.$3;
    if (_w.abs() + twist.abs() < _minimumRotation) return _angle;
    final angle = -2 * atan2(twist, _w);
    _angle = atan2(sin(angle), cos(angle)).clamp(-maxAimAngle, maxAimAngle);
    if (_angle.abs() < _minimumRotation) _angle = 0;
    return _angle;
  }
}
