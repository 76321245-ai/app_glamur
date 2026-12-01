import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Configuración dinámica de la URL de la API PHP/MySQL.
/// Puede cambiarse en tiempo real desde Configuración -> Conexión al servidor.
class ApiConfig {
  static String? _urlPersonalizada;

  static String get defaultUrl {
    if (kIsWeb) {
      final host = Uri.base.host;
      if (host.isNotEmpty) {
        final scheme = Uri.base.scheme == 'https' ? 'https' : 'http';
        return '$scheme://$host/glamaura/api.php';
      }
      return 'http://localhost/glamaura/api.php';
    }
    if (Platform.isAndroid) return 'http://10.0.2.2/glamaura/api.php';
    return 'http://localhost/glamaura/api.php';
  }

  static String get url => (_urlPersonalizada != null && _urlPersonalizada!.isNotEmpty)
      ? _urlPersonalizada!
      : defaultUrl;

  static void setUrl(String? nueva) {
    final clean = nueva?.trim() ?? '';
    _urlPersonalizada = clean.isEmpty ? null : clean;
  }

  /// Convierte una IP como "192.168.1.20" o URL completa en la URL válida de api.php
  static String normalizar(String entrada) {
    final s = entrada.trim();
    if (s.isEmpty) return defaultUrl;
    if (s.startsWith('http://') || s.startsWith('https://')) {
      return s.endsWith('.php') ? s : '$s/glamaura/api.php';
    }
    return 'http://$s/glamaura/api.php';
  }
}

String get apiUrl => ApiConfig.url;
