import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app_router.dart';
import 'core/l10n/locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await MobileAds.instance.initialize();
  await MobileAds.instance.updateRequestConfiguration(
  RequestConfiguration(
    testDeviceIds: ['775D37C090C93B17D75B30D6554F6CC8'],
  ),
);

  await Hive.initFlutter();
  await Hive.openBox<List>('matchHistory');
  await Hive.openBox('userPrefs');
  // Identidad local del modo LAN (sin backend).
  await Hive.openBox('deviceIdentity');

  runApp(const ProviderScope(child: TypeFastApp()));
}

class TypeFastApp extends ConsumerWidget {
  const TypeFastApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // `null` → aún no hay preferencia: se resuelve al idioma del dispositivo.
    final selectedLocale = ref.watch(localeControllerProvider);

    return MaterialApp.router(
      title: 'Type Fast',
      theme: buildTheme(),
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: kAppSupportedLocales,
      locale: selectedLocale,
      localeResolutionCallback: (locale, supportedLocales) {
        for (final supported in supportedLocales) {
          if (supported.languageCode == locale?.languageCode) {
            return supported;
          }
        }
        return supportedLocales.first;
      },
      routerConfig: appRouter,
    );
  }
}
