import 'package:game/domain/entities/gyroscope_reading.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Short enough not to miss the peak of a swing.
const Duration samplingPeriod = Duration(milliseconds: 20);

class GyroscopeDataSource {
  Stream<GyroscopeReading> watchGyroscope() {
    return gyroscopeEventStream(samplingPeriod: samplingPeriod).map(
      (event) => GyroscopeReading(
        x: event.x,
        y: event.y,
        z: event.z,
        timestamp: event.timestamp,
      ),
    );
  }
}
