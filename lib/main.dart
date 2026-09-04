import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app_router.dart';
import 'core/audio/bg_music.dart';
import 'core/l10n/locale_controller.dart';
import 'core/providers.dart';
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

class TypeFastApp extends ConsumerStatefulWidget {
  const TypeFastApp({super.key});

  @override
  ConsumerState<TypeFastApp> createState() => _TypeFastAppState();
}

class _TypeFastAppState extends ConsumerState<TypeFastApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final enabled = ref.read(userPrefsProvider).valueOrNull?.soundEnabled ?? true;
    if (!enabled) return;
    if (state == AppLifecycleState.paused) {
      BgMusic.pause();
    } else if (state == AppLifecycleState.resumed) {
      BgMusic.resume();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(audioSyncProvider);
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
