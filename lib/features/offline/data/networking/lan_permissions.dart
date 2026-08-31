import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:permission_handler/permission_handler.dart';

/// Permisos de red local que Android exige para mDNS/bonsoir y WifiIP.
///
/// - Android 13+ pide `NEARBY_WIFI_DEVICES`.
/// - Android ≤12 pide `ACCESS_FINE_LOCATION` (requerido para anunciar y
///   descubrir servicios mDNS y para `network_info_plus.getWifiIP`).
///
/// iOS no exige permiso previo: el prompt "red local" lo lanza el propio
/// sistema al primer uso de Bonjour.
class LanPermissions {
  static bool get _isAndroid => !kIsWeb && Platform.isAndroid;

  /// Pide el/los permisos necesarios.
  ///
  /// Devuelve `true` si ya estaban concedidos o el usuario los otorgó;
  /// `false` si se denegaron o hay que reintentar desde los ajustes.
  static Future<bool> ensure() async {
    if (!_isAndroid) return true;

    final info = await DeviceInfoPlugin().androidInfo;
    if (info.version.sdkInt >= 33) {
      final status = await Permission.nearbyWifiDevices.request();
      return status.isGranted || status.isLimited;
    }
    final status = await Permission.location.request();
    return status.isGranted || status.isLimited;
  }
}