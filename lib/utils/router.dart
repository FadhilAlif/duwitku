import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/models/receipt_item.dart';
import 'package:duwitku/models/transaction.dart' as t;
import 'package:duwitku/models/wallet.dart';
import 'package:duwitku/models/wallet_group.dart';
import 'package:duwitku/utils/go_router_refresh_stream.dart';
import 'package:duwitku/views/analytics/analytics_screen.dart';
import 'package:duwitku/views/chat_prompt/chat_prompt_screen.dart';
import 'package:duwitku/views/edit_profile/edit_profile_screen.dart';
import 'package:duwitku/views/input_phone/input_phone_screen.dart';
import 'package:duwitku/views/login/login_screen.dart';
import 'package:duwitku/views/main_navigation/main_navigation_screen.dart';
import 'package:duwitku/views/manage_categories/manage_categories_screen.dart';
import 'package:duwitku/views/register/register_screen.dart';
import 'package:duwitku/views/scan_struk/preview_screen.dart';
import 'package:duwitku/views/scan_struk/receipt_review_screen.dart';
import 'package:duwitku/views/scan_struk/scan_struk_screen.dart';
import 'package:duwitku/views/splash/splash_screen.dart';
import 'package:duwitku/views/transaction_form/transaction_form_screen.dart';
import 'package:duwitku/views/voice_input/voice_input_review_screen.dart';
import 'package:duwitku/views/voice_input/voice_input_screen.dart';
import 'package:duwitku/views/wallet/add_edit_wallet_group_screen.dart';
import 'package:duwitku/views/wallet/add_edit_wallet_screen.dart';
import 'package:duwitku/views/wallet/transfer_screen.dart';
import 'package:duwitku/views/wallet/wallet_detail_screen.dart';
import 'package:duwitku/views/wallet/wallet_group_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final refreshListenable = GoRouterRefreshStream(
    authRepository.onAuthStateChange,
  );
  ref.onDispose(refreshListenable.dispose);

  final goRouter = GoRouter(
    refreshListenable: refreshListenable,
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/main',
        builder: (context, state) => const MainNavigationScreen(),
      ),
      GoRoute(
        path: '/manage_categories',
        builder: (context, state) => const ManageCategoriesScreen(),
      ),
      GoRoute(
        path: '/scan_struk',
        builder: (context, state) => const ScanStrukScreen(),
      ),
      GoRoute(
        path: '/scan_struk/preview',
        builder: (context, state) {
          final imagePath = state.extra as String;
          return PreviewScreen(imagePath: imagePath);
        },
      ),
      GoRoute(
        path: '/receipt_review',
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          final items = args['items'] as List<ReceiptItem>;
          final imageUrl = args['imageUrl'] as String?;
          return ReceiptReviewScreen(items: items, imageUrl: imageUrl);
        },
      ),
      GoRoute(
        path: '/voice_input_review',
        builder: (context, state) {
          final items = state.extra as List<ReceiptItem>;
          return VoiceInputReviewScreen(items: items);
        },
      ),
      GoRoute(
        path: '/voice_input',
        builder: (context, state) => const VoiceInputScreen(),
      ),
      GoRoute(
        path: '/chat_prompt',
        builder: (context, state) => const ChatPromptScreen(),
      ),
      GoRoute(
        path: '/transaction_form',
        builder: (context, state) {
          final transaction = state.extra as t.Transaction?;
          return TransactionFormScreen(transaction: transaction);
        },
      ),
      GoRoute(
        path: '/edit_profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/input_phone',
        builder: (context, state) => const InputPhoneScreen(),
      ),
      GoRoute(
        path: '/add_edit_wallet',
        builder: (context, state) {
          final wallet = state.extra as Wallet?;
          return AddEditWalletScreen(wallet: wallet);
        },
      ),
      GoRoute(
        path: '/wallet_detail',
        builder: (context, state) {
          final wallet = state.extra as Wallet;
          return WalletDetailScreen(wallet: wallet);
        },
      ),
      GoRoute(
        path: '/transfer',
        builder: (context, state) {
          final wallet = state.extra as Wallet?;
          return TransferScreen(sourceWallet: wallet);
        },
      ),
      GoRoute(
        path: '/wallet_groups',
        builder: (context, state) => const WalletGroupScreen(),
      ),
      GoRoute(
        path: '/add_edit_wallet_group',
        builder: (context, state) {
          final group = state.extra as WalletGroup?;
          return AddEditWalletGroupScreen(group: group);
        },
      ),
      GoRoute(
        path: '/analytics',
        builder: (context, state) => const AnalyticsScreen(),
      ),
    ],
    redirect: (context, state) {
      final isAuth = authRepository.currentSession != null;
      final isSplashing = state.matchedLocation == '/';
      final isLoggingIn =
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (!isAuth && !isLoggingIn) {
        if (isSplashing) {
          return null;
        }
        return '/login';
      }

      if (isAuth && isLoggingIn) {
        return '/';
      }

      return null;
    },
  );

  ref.onDispose(goRouter.dispose);
  return goRouter;
});
