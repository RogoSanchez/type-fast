import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:type_fast/l10n/app_localizations.dart';

/// Distingue "sin internet en absoluto" de "Firebase/Google no disponible
/// desde esta IP" (bloqueo por restricciones de exportación de Google hacia
/// ciertos países, incl. Cuba). El chequeo debe ser una petición HTTP real:
/// el bloqueo puede ocurrir a nivel de aplicación después de que el TCP/TLS
/// ya se completó, así que un simple socket abierto no alcanza para
/// detectarlo. Por el mismo motivo (Firebase usa Anycast con múltiples
/// edges), el resultado puede no ser 100% consistente entre intentos.
Future<String> diagnoseNetworkIssue() async {
  debugPrint("Testeando conectividad");

  final generalOk = await _canReachHttp('https://cloudflare.com');
  debugPrint("Internet:${generalOk.toString()}");

  if (!generalOk) return 'network-request-failed';

  final firebaseOk = await _canReachHttp('https://console.firebase.google.com');
  debugPrint("Firebase:${firebaseOk.toString()}");

  if (!firebaseOk) return 'network-blocked-google';

  return 'network-request-failed';
}

Future<bool> _canReachHttp(String url) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);

  try {
    final request = await client
        .getUrl(Uri.parse(url))
        .timeout(const Duration(seconds: 15));

    final response = await request.close().timeout(const Duration(seconds: 15));
    await response.drain();
    return true;
  } catch (_) {
    return false;
  } finally {
    client.close(force: true);
  }
}

String authErrorMessage(AppLocalizations l10n, String code) {
  return switch (code) {
    'invalid-email' => l10n.authErrorInvalidEmail,
    'user-disabled' => l10n.authErrorUserDisabled,
    'invalid-credential' => l10n.authErrorInvalidCredentials,
    'wrong-password' => l10n.authErrorWrongPassword,
    'email-already-in-use' => l10n.authErrorEmailInUse,
    'weak-password' => l10n.authErrorWeakPassword,
    'too-many-requests' => l10n.authErrorTooManyRequests,
    'network-request-failed' => l10n.authErrorNoConnection,
    'network-blocked-google' => l10n.authErrorGoogleBlocked,
    'operation-not-allowed' => l10n.authErrorOperationNotAllowed,
    'google-not-configured' => l10n.authErrorGoogleNotConfigured,
    'sign-in-failed-google' => l10n.authErrorSignInFailedGoogle,
    _ => l10n.authErrorSignInFailed,
  };
}
