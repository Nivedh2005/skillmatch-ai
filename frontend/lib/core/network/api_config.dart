import 'dart:io' show Platform;

/// SINGLE CONFIGURATION POINT for the backend base URL.
///
/// - Android emulator reaches the host machine's localhost via 10.0.2.2.
/// - iOS simulator can use localhost directly.
/// - A PHYSICAL DEVICE cannot reach "localhost" or "10.0.2.2" — replace
///   [physicalDeviceBaseUrl] below with your computer's LAN IP address,
///   e.g. "http://192.168.1.42:5000/api" (find it with `ipconfig` on
///   Windows or `ifconfig`/`ip addr` on macOS/Linux), and make sure your
///   phone is on the same Wi-Fi network as your computer.
class ApiConfig {
  ApiConfig._();

  static const bool useEmulator = false;

  static const String physicalDeviceBaseUrl = 'http://192.168.1.124:5000/api';

  static String get baseUrl {
    if (!useEmulator) return physicalDeviceBaseUrl;
    if (Platform.isAndroid) return 'http://10.0.2.2:5000/api';
    return 'http://127.0.0.1:5000/api'; // iOS simulator / desktop
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
