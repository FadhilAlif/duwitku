import 'dart:async';

import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/models/category.dart';
import 'package:duwitku/models/transaction.dart';
import 'package:duwitku/models/wallet.dart';
import 'package:duwitku/providers/category_provider.dart';
import 'package:duwitku/providers/home_provider.dart';
import 'package:duwitku/providers/profile_provider.dart';
import 'package:duwitku/providers/wallet_provider.dart';
import 'package:duwitku/repositories/auth_repository.dart';
import 'package:duwitku/repositories/profile_repository.dart';
import 'package:duwitku/utils/router.dart';
import 'package:duwitku/views/input_phone/input_phone_screen.dart';
import 'package:duwitku/views/login/login_screen.dart';
import 'package:duwitku/views/main_navigation/main_navigation_screen.dart';
import 'package:duwitku/views/splash/splash_screen.dart';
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

      // Pastikan timer 2 detik dari SplashScreen awal sudah tuntas sebelum teardown.
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets(
    'authenticated user without phone redirects from /login -> / -> /input_phone',
    (tester) async {
      final container = await pumpApp(
        tester,
        authenticated: true,
        phoneNumber: null,
      );
      final router = container.read(routerProvider);

      router.go('/login');
      await tester.pump();
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byType(InputPhoneScreen), findsOneWidget);
    },
  );

  testWidgets(
    'authenticated user with phone redirects to /main and live sign-out redirects to /login',
    (tester) async {
      final container = await pumpApp(
        tester,
        authenticated: true,
        phoneNumber: '628123456789',
      );
      final router = container.read(routerProvider);

      router.go('/login');
      await tester.pump();
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byType(MainNavigationScreen), findsOneWidget);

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
