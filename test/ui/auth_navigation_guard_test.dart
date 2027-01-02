import 'dart:async';

import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/home_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/core/providers/transaction_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/core/router/app_router.dart';
import 'package:duwitku/data/repositories/auth_repository.dart';
import 'package:duwitku/data/repositories/profile_repository.dart';
import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/domain/models/user_profile.dart';
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/ui/features/auth/input_phone_screen.dart';
import 'package:duwitku/ui/features/auth/login_screen.dart';
import 'package:duwitku/ui/features/home/home_screen.dart';
import 'package:duwitku/ui/features/profile/profile_screen.dart';
import 'package:duwitku/ui/features/shell/main_shell_screen.dart';
import 'package:duwitku/ui/features/transactions/transaction_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/mock_supabase.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late MockAuthRepository mockAuthRepo;
  late MockProfileRepository mockProfileRepo;
  late MockSession mockSession;
  late MockUser mockUser;
  late StreamController<AuthState> authStreamController;

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    mockAuthRepo = MockAuthRepository();
    mockProfileRepo = MockProfileRepository();
    mockSession = MockSession();
    mockUser = MockUser();
    authStreamController = StreamController<AuthState>.broadcast();

    when(() => mockUser.id).thenReturn('user-1');
    when(() => mockSession.user).thenReturn(mockUser);
    when(
      () => mockAuthRepo.onAuthStateChange,
    ).thenAnswer((_) => authStreamController.stream);
  });

  tearDown(() async {
    await authStreamController.close();
  });

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    required bool authenticated,
    String? phoneNumber,
  }) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    when(
      () => mockAuthRepo.currentSession,
    ).thenReturn(authenticated ? mockSession : null);
    when(
      () => mockAuthRepo.currentUser,
    ).thenReturn(authenticated ? mockUser : null);
    when(
      () => mockProfileRepo.getPhoneNumber('user-1'),
    ).thenAnswer((_) async => phoneNumber);

    final harness = SupabaseTestHarness();
    if (authenticated) {
      harness.setAuthenticated('user-1');
    } else {
      harness.setUnauthenticated();
    }

    final container = ProviderContainer(
      overrides: [
        supabaseClientProvider.overrideWithValue(harness.client),
        authRepositoryProvider.overrideWithValue(mockAuthRepo),
        profileRepositoryProvider.overrideWithValue(mockProfileRepo),
        currentUserIdProvider.overrideWithValue(
          authenticated ? 'user-1' : null,
        ),
        homeMonthTransactionsProvider.overrideWith(
          (_) => Stream.value(const <Transaction>[]),
        ),
        homePreviousMonthTransactionsProvider.overrideWith(
          (_) => Stream.value(const <Transaction>[]),
        ),
        homeLast7DaysTransactionsProvider.overrideWith(
          (_) => Stream.value(const <Transaction>[]),
        ),
        homeRecentTransactionsProvider.overrideWith(
          (_) => Stream.value(const <Transaction>[]),
        ),
        homeMonthBudgetsProvider.overrideWith(
          (_) => Stream.value(const <Budget>[]),
        ),
        filteredTransactionsStreamProvider.overrideWith(
          (_) => Stream.value(const <Transaction>[]),
        ),
        profileStreamProvider.overrideWith(
          (_) => Stream.value(
            UserProfile(
              id: 'user-1',
              email: 'fadhil@example.com',
              displayName: 'Fadhil',
              phoneNumber: phoneNumber,
            ),
          ),
        ),
        categoriesStreamProvider.overrideWith(
          (_) => Stream.value(const <Category>[]),
        ),
        walletsStreamProvider.overrideWith(
          (_) => Stream.value(const <Wallet>[]),
        ),
        totalAssetsProvider.overrideWith((_) => Stream.value(0.0)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) =>
              MaterialApp.router(routerConfig: ref.watch(routerProvider)),
        ),
      ),
    );
    return container;
  }

  testWidgets(
    'unauthenticated user navigating to protected routes redirects to /login',
    (tester) async {
      final container = await pumpApp(tester, authenticated: false);
      final router = container.read(routerProvider);

      router.go('/main');
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      router.go('/manage_categories');
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets(
    'authenticated user without phone redirects immediately from /login to /input_phone',
    (tester) async {
      final container = await pumpApp(
        tester,
        authenticated: true,
        phoneNumber: null,
      );
      final router = container.read(routerProvider);

      await tester.pumpAndSettle();
      expect(find.byType(InputPhoneScreen), findsOneWidget);

      router.go('/login');
      await tester.pumpAndSettle();
      expect(find.byType(InputPhoneScreen), findsOneWidget);
    },
  );

  testWidgets(
    'authenticated user enters MainShellScreen, switches branches, and redirects on sign-out',
    (tester) async {
      final container = await pumpApp(
        tester,
        authenticated: true,
        phoneNumber: '628123456789',
      );
      final router = container.read(routerProvider);

      await tester.pumpAndSettle();
      expect(find.byType(MainShellScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsOneWidget);

      // Pastikan redirect /login saat sudah login tidak memicu Duplicate GlobalKey.
      router.go('/login');
      await tester.pumpAndSettle();
      expect(find.byType(MainShellScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsOneWidget);

      // Pindah cabang via StatefulShellRoute.indexedStack & docked 5-slot bar.
      await tester.tap(find.byKey(const ValueKey('nav_tab_1')));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionScreen), findsOneWidget);

      // Verifikasi tombol '+' tengah membuka Quick Add bottom sheet.
      await tester.tap(find.byKey(const ValueKey('nav_quick_add_button')));
      await tester.pumpAndSettle();
      expect(find.text('Catat Transaksi'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nav_tab_3')));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);

      // Simulasikan logout langsung dari stream auth.
      when(() => mockAuthRepo.currentSession).thenReturn(null);
      when(() => mockAuthRepo.currentUser).thenReturn(null);
      authStreamController.add(
        const AuthState(AuthChangeEvent.signedOut, null),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );
}
