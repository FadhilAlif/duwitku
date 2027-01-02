import 'dart:async';

import 'package:duwitku/core/providers/app_info_provider.dart';
import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/core/providers/ui_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/data/repositories/auth_repository.dart';
import 'package:duwitku/domain/models/user_profile.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/models/wallet_transfer.dart';
import 'package:duwitku/ui/core/theme/app_theme.dart';
import 'package:duwitku/ui/features/auth/login_screen.dart';
import 'package:duwitku/ui/features/profile/profile_screen.dart';
import 'package:duwitku/ui/features/wallet/transfer_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  final sampleWallets = [
    Wallet(
      id: 'w-bca',
      userId: 'user-1',
      name: 'BCA',
      initialBalance: 1500000,
      type: WalletType.bank,
      isActive: true,
      createdAt: DateTime.utc(2026, 1, 1),
    ),
    Wallet(
      id: 'w-gopay',
      userId: 'user-1',
      name: 'GoPay',
      initialBalance: 350000,
      type: WalletType.eWallet,
      isActive: true,
      createdAt: DateTime.utc(2026, 1, 2),
    ),
  ];

  final sampleTransfers = [
    WalletTransfer(
      id: 't-1',
      userId: 'user-1',
      fromWalletId: 'w-bca',
      toWalletId: 'w-gopay',
      amount: 250000,
      note: 'Top up rutin',
      createdAt: DateTime(2026, 12, 30, 14, 30),
    ),
  ];

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('TransferHistoryScreen renders transfers and masks when hidden', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWithValue('user-1'),
        walletsStreamProvider.overrideWith((_) => Stream.value(sampleWallets)),
        walletTransfersStreamProvider.overrideWith(
          (_) => Stream.value(sampleTransfers),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const TransferHistoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('BCA → GoPay'), findsOneWidget);
    expect(find.text('Top up rutin'), findsOneWidget);
    // Default saldo disembunyikan.
    expect(find.text('Rp 250.000'), findsNothing);

    await container
        .read(isWalletBalanceVisibleProvider.notifier)
        .setVisible(true);
    await tester.pumpAndSettle();
    expect(find.text('Rp 250.000'), findsWidgets);
  });

  testWidgets('TransferHistoryScreen renders empty state when list is empty', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('user-1'),
          walletsStreamProvider.overrideWith(
            (_) => Stream.value(sampleWallets),
          ),
          walletTransfersStreamProvider.overrideWith(
            (_) => Stream.value(const <WalletTransfer>[]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const TransferHistoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum Ada Riwayat Transfer'), findsOneWidget);
    expect(find.text('Transfer Dana'), findsOneWidget);
  });

  testWidgets(
    'LoginScreen forgot password sheet validates email and enforces BR-11 guard',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mockAuthRepo = _MockAuthRepository();
      final completer = Completer<void>();
      when(
        () => mockAuthRepo.resetPasswordForEmail(any()),
      ).thenAnswer((_) => completer.future);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(mockAuthRepo)],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('login_forgot_password_button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Atur Ulang Kata Sandi'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('forgot_password_email_field')),
        'bukan-email',
      );
      await tester.tap(
        find.byKey(const ValueKey('forgot_password_submit_button')),
      );
      await tester.pump();
      expect(find.text('Silakan masukkan email yang valid'), findsOneWidget);
      verifyNever(() => mockAuthRepo.resetPasswordForEmail(any()));

      await tester.enterText(
        find.byKey(const ValueKey('forgot_password_email_field')),
        'user@example.com',
      );
      await tester.tap(
        find.byKey(const ValueKey('forgot_password_submit_button')),
      );
      await tester.pump();

      // Double-tap saat loading tidak boleh memanggil repo dua kali (BR-11).
      await tester.tap(
        find.byKey(const ValueKey('forgot_password_submit_button')),
        warnIfMissed: false,
      );
      await tester.pump();
      verify(
        () => mockAuthRepo.resetPasswordForEmail('user@example.com'),
      ).called(1);

      completer.complete();
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Tautan atur ulang kata sandi telah dikirim ke user@example.com.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'ProfileScreen displays dynamic version from appVersionProvider',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('user-1'),
            currentUserProvider.overrideWithValue(null),
            profileStreamProvider.overrideWith(
              (_) => Stream.value(
                UserProfile(
                  id: 'user-1',
                  email: 'fadhil@example.com',
                  displayName: 'Fadhil',
                ),
              ),
            ),
            appVersionProvider.overrideWith((_) async => 'v4.0.0 (1)'),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('profile_app_version')), findsOneWidget);
      expect(find.text('Duwitku v4.0.0 (1)'), findsOneWidget);
    },
  );
}
