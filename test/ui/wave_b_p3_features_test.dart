import 'dart:async';

import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/notification_provider.dart';
import 'package:duwitku/core/providers/prefs_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/data/repositories/transaction_repository.dart';
import 'package:duwitku/data/services/local_prefs_service.dart';
import 'package:duwitku/data/services/notification_service.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/notification_schedule.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/user_profile.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/core/theme/app_theme.dart';
import 'package:duwitku/ui/features/profile/notification_scheduler_screen.dart';
import 'package:duwitku/ui/features/transactions/import_csv_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockNotificationService extends Mock
    implements NotificationSchedulerClient {}

class _MockTransactionRepository extends Mock
    implements TransactionRepository {}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    registerFallbackValue(const <NotificationSchedule>[]);
    registerFallbackValue(
      const NotificationSchedule(
        id: 1,
        title: 't',
        body: 'b',
        hour: 20,
        minute: 0,
        weekdays: {1},
      ),
    );
    registerFallbackValue(const <Transaction>[]);
  });

  testWidgets(
    'NotificationSchedulerScreen creates, persists, toggles, and deletes schedules (BR-12)',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final mockService = _MockNotificationService();

      when(() => mockService.syncAllSchedules(any())).thenAnswer((_) async {});
      when(
        () => mockService.requestPermissions(),
      ).thenAnswer((_) async => true);
      when(() => mockService.cancelSchedule(any())).thenAnswer((_) async {});

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            notificationServiceProvider.overrideWithValue(mockService),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const NotificationSchedulerScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Belum Ada Pengingat'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('notif_add_fab')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('notif_title_field')),
        'Catat Harian',
      );
      await tester.enterText(
        find.byKey(const ValueKey('notif_body_field')),
        'Jangan lupa catat kopi hari ini',
      );
      await tester.tap(find.byKey(const ValueKey('notif_save_button')));
      await tester.pumpAndSettle();

      expect(find.text('Catat Harian'), findsOneWidget);
      expect(
        prefs.getString(LocalPrefsService.notificationSchedulesKey),
        isNotNull,
      );
      verify(() => mockService.syncAllSchedules(any())).called(1);

      // Toggle off
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      verify(() => mockService.syncAllSchedules(any())).called(1);

      // Hapus via dialog konfirmasi BR-12
      await tester.tap(find.byTooltip('Hapus jadwal'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Jadwal Pengingat'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Belum Ada Pengingat'), findsOneWidget);
      verify(() => mockService.cancelSchedule(any())).called(1);
    },
  );

  testWidgets(
    'ImportCsvScreen parses pasted CSV, previews rows, and imports batch with BR-11 guard',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mockRepo = _MockTransactionRepository();
      final completer = Completer<void>();
      List<Transaction>? imported;
      when(() => mockRepo.addTransactions(any())).thenAnswer((invocation) {
        imported = invocation.positionalArguments.first as List<Transaction>;
        return completer.future;
      });

      final wallets = [
        Wallet(
          id: 'w-bca',
          userId: 'user-1',
          name: 'BCA',
          initialBalance: 1000000,
          type: WalletType.bank,
          isActive: true,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      ];
      final categories = [
        Category(id: 1, name: 'Makan', type: CategoryType.expense),
        Category(id: 2, name: 'Gaji', type: CategoryType.income),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('user-1'),
            transactionRepositoryProvider.overrideWithValue(mockRepo),
            walletsStreamProvider.overrideWith((_) => Stream.value(wallets)),
            categoriesStreamProvider.overrideWith(
              (_) => Stream.value(categories),
            ),
            profileStreamProvider.overrideWith(
              (_) => Stream.value(
                UserProfile(id: 'user-1', defaultWalletId: 'w-bca'),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const ImportCsvScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('import_csv_paste_button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('import_csv_paste_field')),
        'Tanggal,Kategori,Deskripsi,Tipe,Jumlah\n'
        '2026-10-05,Makan,Bakso,Pengeluaran,25000\n'
        '2026-10-25,Gaji,Gaji Bulanan,Pemasukan,5000000',
      );
      await tester.tap(find.byKey(const ValueKey('import_csv_load_button')));
      await tester.pumpAndSettle();

      expect(find.text('Bakso'), findsOneWidget);
      expect(find.text('Gaji Bulanan'), findsOneWidget);
      expect(find.text('Import 2 Transaksi'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('import_csv_submit_button')));
      await tester.pump();
      // Double-tap saat importing tidak boleh memanggil repo dua kali (BR-11)
      await tester.tap(
        find.byKey(const ValueKey('import_csv_submit_button')),
        warnIfMissed: false,
      );
      await tester.pump();

      verify(() => mockRepo.addTransactions(any())).called(1);
      expect(imported, hasLength(2));
      expect(imported![0].amount, 25000);
      expect(imported![1].amount, 5000000);

      completer.complete();
      await tester.pumpAndSettle();
    },
  );
}
