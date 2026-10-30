import 'package:flutter/material.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/app_sizes.dart';
import 'package:game/app/theme/app_text_styles.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(fontFamily: AppTextStyles.body.fontFamily),
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: AppSizes.maxTextScale,
        child: child!,
      ),
      // TODO: replace with the splash screen once it exists.
      home: const Scaffold(),
    );
  }
}
