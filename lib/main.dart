import 'dart:async';

import 'package:duwitku/core/providers/notification_provider.dart';
import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:duwitku/core/router/app_router.dart';
import 'package:duwitku/data/services/local_prefs_service.dart';
import 'package:duwitku/data/services/notification_service.dart';
import 'package:duwitku/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');
  final url = dotenv.env['SUPABASE_URL'];
  final anonKey = dotenv.env['SUPABASE_ANON_KEY'];

  await Supabase.initialize(url: url!, anonKey: anonKey!);
  await initializeDateFormatting('id_ID', null);
  final prefs = await SharedPreferences.getInstance();

  final notificationService = FlutterLocalNotificationService();
  try {
    await notificationService.initialize();
    final savedSchedules = LocalPrefsService(prefs).getNotificationSchedules();
    if (savedSchedules.isNotEmpty) {
      unawaited(notificationService.syncAllSchedules(savedSchedules));
    }
  } catch (e) {
    debugPrint('Notification startup skipped: $e');
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      routerConfig: router,
      title: 'Duwitku',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
    );
  }
}
