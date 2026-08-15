import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Opciones de configuración de Firebase.
///
/// RELLENA estos valores con los de tu proyecto Firebase y luego puedes
/// borrar esta clase y usar el paquete `flutterfire_cli`:
///   `dart pub global activate flutterfire_cli`
///   `flutterfire configure`
/// Eso genera un `firebase_options.dart` oficial.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnimplementedError(
        'Configura las opciones web en este archivo (apiKey, appId, etc.) '
        'o ejecuta flutterfire configure.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnimplementedError('Plataforma no soportada todavía.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD2pK31RSm4htbzaeHTTnJreZZ834DZiGA',
    appId: '1:1002851251686:android:80261b9e95f1e0c2749227',
    messagingSenderId: '1002851251686',
    projectId: 'type-fast-rogo',
    databaseURL: 'https://type-fast-rogo-default-rtdb.firebaseio.com',
    storageBucket: 'type-fast-rogo.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBQiCgw3dtT82c9Bfy5JKgBOF3x7aVmBCI',
    appId: '1:1002851251686:ios:1f42ec42ba9ed94a749227',
    messagingSenderId: '1002851251686',
    projectId: 'type-fast-rogo',
    databaseURL: 'https://type-fast-rogo-default-rtdb.firebaseio.com',
    storageBucket: 'type-fast-rogo.firebasestorage.app',
    iosBundleId: 'com.example.typeFast',
  );
}
