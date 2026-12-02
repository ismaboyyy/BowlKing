import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:game/domain/entities/gyroscope_reading.dart';
import 'package:game/domain/entities/throw_aim.dart';

final DateTime _start = DateTime(2026, 11, 17);
GyroscopeReading _at(int time, {double x = 0, double y = 0, double z = 0}) =>
    GyroscopeReading(
      x: x,
      y: y,
      z: z,
      timestamp: _start.add(Duration(milliseconds: time)),
    );
ThrowAim _aim() => ThrowAim((x: 0, y: 0, z: 9.81));

void main() {
  test('each initial grip starts centered', () {
    expect(_aim().add(_at(0)), 0);
    for (final gravity in [
      (x: 0.0, y: 9.81, z: 0.0),
      (x: 9.81, y: 0.0, z: 0.0),
      (x: 0.0, y: 0.0, z: -9.81),
    ]) {
      final aim = ThrowAim(gravity)..add(_at(0));
      expect(aim.add(_at(100)), 0);
      expect(
        aim.add(
          _at(
            200,
            x: -gravity.x / 9.81,
            y: -gravity.y / 9.81,
            z: -gravity.z / 9.81,
          ),
        ),
        closeTo(0.1, 1e-9),
      );
    }
  });
  test('invalid gravity cannot establish a reference', () {
    expect(() => ThrowAim((x: 0, y: 0, z: 0)), throwsArgumentError);
    expect(() => ThrowAim((x: double.nan, y: 0, z: 0)), throwsArgumentError);
  });
  test('clockwise turns aim right and counterclockwise turns aim left', () {
    for (final sign in [-1.0, 1.0]) {
      final aim = _aim()..add(_at(0));
      expect(
        aim.add(_at(100, z: sign * pi / 2)),
        closeTo(-sign * pi / 20, 1e-9),
      );
    }
  });
  test('a forward and backward arm swing does not steer the aim', () {
    final aim = _aim()..add(_at(0));
    expect(aim.add(_at(200, x: 5)), closeTo(0, 1e-9));
    expect(aim.add(_at(400, x: -10)), closeTo(0, 1e-9));
  });
  test('pitching the phone preserves its heading', () {
    final aim = _aim()..add(_at(0));
    final heading = aim.add(_at(100, z: -2));
    expect(aim.add(_at(300, x: 5)), closeTo(heading, 1e-9));
  });
  test('each throw resets the center and extreme turns are bounded', () {
    final aim = _aim()..add(_at(0));
    expect(aim.add(_at(1000, z: -1)), maxAimAngle);
    expect(_aim().add(_at(1000)), 0);
  });

  test('the initial gravity reference compensates for a slight tilt', () {
    final aim = ThrowAim((x: 0, y: 3, z: 9))..add(_at(0));
    final length = sqrt(90);
    expect(
      aim.add(_at(100, y: -3 / length, z: -9 / length)),
      closeTo(0.1, 1e-9),
    );
  });
  group('forward, noted as the aim is locked', () {
    // The way up as the accelerometer reads it, for each way to hold the phone
    const grips = {
      'upright': (x: 0.0, y: 9.81, z: 0.0),
      'tilted': (x: 0.0, y: 6.9, z: 6.9),
      'flat': (x: 0.0, y: 0.0, z: 9.81),
    };

    for (final MapEntry(key: grip, value: gravity) in grips.entries) {
      test('a forward swing turns positively with the phone $grip', () {
        final aim = ThrowAim(gravity)
          ..add(_at(0))
          ..lock();
        expect(aim.sideRate(_at(100, x: 4)), closeTo(4, 1e-9));
        expect(aim.sideRate(_at(100, x: -4)), closeTo(-4, 1e-9));
        expect(aim.sideRate(_at(100, y: 3, z: 3)), closeTo(0, 1e-9));
      });
    }

    test('turning the wrist after the lock keeps the same forward', () {
      final aim = ThrowAim(grips['upright']!)
        ..add(_at(0))
        ..lock()
        // A quarter turn around the vertical moves the side axis to z
        ..add(_at(1_000, y: pi / 2));
      expect(aim.sideRate(_at(1_020, z: 5)), closeTo(5, 1e-9));
    });

    test('without a lock or a clear forward, no turn leans either way', () {
      final unlocked = ThrowAim(grips['flat']!)..add(_at(0));
      expect(unlocked.sideRate(_at(100, x: -4)), 0);

      // The top and the back of the phone both point straight up or down
      final unclear = ThrowAim((x: 0, y: 7, z: -7))
        ..add(_at(0))
        ..lock();
      expect(unclear.sideRate(_at(100, x: -4)), 0);
    });
  });

  test('duplicate and out of order timestamps do not change the reference', () {
    final aim = _aim()..add(_at(100));
    expect(aim.add(_at(0, z: -10)), 0);
    expect(aim.add(_at(100, z: -10)), 0);
    expect(aim.add(_at(200, z: -1)), closeTo(0.1, 1e-9));
  });
}
