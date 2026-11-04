import 'dart:ui';

class SystemLocaleDataSource {
  const SystemLocaleDataSource();

  String readLanguageCode() => PlatformDispatcher.instance.locale.languageCode;
}
