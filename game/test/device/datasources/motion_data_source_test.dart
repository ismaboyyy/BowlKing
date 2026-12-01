import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:game/device/datasources/motion_data_source.dart';

class _TestMotionDataSource extends MotionDataSource {
  final readings = StreamController<({double x, double y, double z})>();

  @override
  Stream<({double x, double y, double z})> watchAccelerometer() =>
      readings.stream;
}

void main() {
  test(
    'calibration waits for the longer sample window and averages it',
    () async {
      final source = _TestMotionDataSource();
      addTearDown(source.readings.close);
      var completed = false;
      final calibration = source.readGravity()..then((_) => completed = true);

      for (var i = 0; i < 74; i++) {
        source.readings.add((x: 0, y: 0, z: 10));
      }
      await pumpEventQueue();
      expect(completed, isFalse);

      source.readings.add((x: 75, y: 0, z: 10));
      expect(await calibration, (x: 1, y: 0, z: 10));
      expect(source.readings.hasListener, isFalse);
    },
  );
}
