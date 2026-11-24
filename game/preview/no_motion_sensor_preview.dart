import 'package:flutter/material.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/pages/no_motion_sensor/no_motion_sensor_page.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';
import 'package:game/domain/entities/motion_sensor.dart';

final List<({String language, Set<MotionSensor> missing})> _samples = [
  for (final language in ['en', 'fr'])
    for (final missing in [
      {MotionSensor.accelerometer},
      {MotionSensor.gyroscope},
      MotionSensor.values.toSet(),
    ])
      (language: language, missing: missing),
];

void main() => runApp(const _NoMotionSensorPreview());

class _NoMotionSensorPreview extends StatefulWidget {
  const _NoMotionSensorPreview();

  @override
  State<_NoMotionSensorPreview> createState() => _NoMotionSensorPreviewState();
}

class _NoMotionSensorPreviewState extends State<_NoMotionSensorPreview> {
  var _index = 0;

  @override
  Widget build(BuildContext context) {
    final sample = _samples[_index];
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: Locale(sample.language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(fontFamily: AppTextStyles.body.fontFamily),
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: AppSizes.maxTextScale,
        child: child!,
      ),
      home: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _index = (_index + 1) % _samples.length),
        child: NoMotionSensorPage(
          key: ValueKey(_index),
          missing: sample.missing,
        ),
      ),
    );
  }
}
