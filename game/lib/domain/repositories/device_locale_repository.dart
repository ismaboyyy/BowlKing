import 'package:game/domain/entities/language.dart';

abstract interface class DeviceLocaleRepository {
  Language? readDeviceLanguage();
}
