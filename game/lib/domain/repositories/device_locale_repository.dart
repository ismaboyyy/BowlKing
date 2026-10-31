import 'package:game/domain/entities/language.dart';

abstract interface class DeviceLocaleRepository {
  /// Null when the phone's language is neither English nor French.
  Language? readDeviceLanguage();
}
