import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../firebase_options.dart';

class AppInitResult {
  const AppInitResult({
    required this.firebaseReady,
    required this.hiveReady,
    required this.adsReady,
    required this.totalMillis,
  });

  final bool firebaseReady;
  final bool hiveReady;
  final bool adsReady;
  final int totalMillis;
}

class AppInit {
  const AppInit._();

  static const _adsTestDeviceIds = ['775D37C090C93B17D75B30D6554F6CC8'];

  static Future<AppInitResult> run() async {
    final started = DateTime.now();

    final firebaseReady = await _safe(() async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
      return true;
    }, 'firebase');

    final hiveReady = await _safe(() async {
      await Hive.initFlutter();
      await Future.wait<dynamic>([
        Hive.openBox<List>('matchHistory'),
        Hive.openBox('userPrefs'),
        Hive.openBox('deviceIdentity'),
      ]);
      return true;
    }, 'hive');

    SchedulerBinding.instance.addPostFrameCallback((_) {
      _safe(() async {
        try {
          await _requestUmpConsent().timeout(const Duration(seconds: 8));
        } catch (_) {}
        await MobileAds.instance.initialize();
        await MobileAds.instance.updateRequestConfiguration(
          RequestConfiguration(
            testDeviceIds: _adsTestDeviceIds,
            maxAdContentRating: MaxAdContentRating.g,
          ),
        );
        return true;
      }, 'ads');
    });

    final totalMillis = DateTime.now().difference(started).inMilliseconds;
    debugPrint('[AppInit] completed in ${totalMillis}ms '
        '(firebase=$firebaseReady, hive=$hiveReady)');

    return AppInitResult(
      firebaseReady: firebaseReady,
      hiveReady: hiveReady,
      adsReady: false,
      totalMillis: totalMillis,
    );
  }

  static Future<void> _requestUmpConsent() {
    final done = Completer<void>();
    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(tagForUnderAgeOfConsent: false),
        () async {
          try {
            if (await ConsentInformation.instance.isConsentFormAvailable()) {
              ConsentForm.loadConsentForm(
                (form) => form.show((_) => done.complete()),
                (_) => done.complete(),
              );
            } else {
              done.complete();
            }
          } catch (_) {
            if (!done.isCompleted) done.complete();
          }
        },
        (_) {
          if (!done.isCompleted) done.complete();
        },
      );
    } catch (_) {
      if (!done.isCompleted) done.complete();
    }
    return done.future;
  }

  static Future<bool> _safe(Future<bool> Function() task, String label) async {
    try {
      return await task();
    } catch (e, st) {
      debugPrint('[AppInit:$label] failed: $e\n$st');
      return false;
    }
  }
}
