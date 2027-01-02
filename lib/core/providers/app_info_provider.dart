import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Mengambil versi aplikasi secara dinamis dari metadata platform (`pubspec.yaml`).
///
/// Mengembalikan fallback `'v4.0.0'` bila platform channel tidak tersedia (mis. di widget test).
final appVersionProvider = FutureProvider<String>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    if (info.version.isEmpty) return 'v4.0.0';
    return info.buildNumber.isNotEmpty
        ? 'v${info.version} (${info.buildNumber})'
        : 'v${info.version}';
  } catch (_) {
    return 'v4.0.0';
  }
});
