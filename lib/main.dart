import 'dart:ui';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_router.dart';
import 'core/audio/bg_music.dart';
import 'core/init/app_init.dart';
import 'core/l10n/locale_controller.dart';
import 'core/providers.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/domain/entities/user_profile.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppInit.run();
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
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

    ref.listen<AsyncValue<UserProfile?>>(
      currentUserProvider,
      (prev, next) {
        final wasAuthed = prev?.valueOrNull != null;
        final isAuthed = next.valueOrNull != null;
        if (wasAuthed && !isAuthed) {
          BgMusic.stop();
          BgMusic.dispose();
        }
      },
    );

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
