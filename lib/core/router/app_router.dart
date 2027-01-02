import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/router/go_router_refresh_stream.dart';
import 'package:duwitku/domain/models/receipt_item.dart';
import 'package:duwitku/domain/models/transaction.dart' as t;
import 'package:duwitku/domain/models/wallet.dart';
import 'package:duwitku/domain/models/wallet_group.dart';
import 'package:duwitku/ui/features/ai_input/chat_prompt_screen.dart';
import 'package:duwitku/ui/features/ai_input/preview_screen.dart';
import 'package:duwitku/ui/features/ai_input/scan_struk_screen.dart';
import 'package:duwitku/ui/features/ai_input/transaction_batch_review_screen.dart';
import 'package:duwitku/ui/features/ai_input/voice_input_screen.dart';
import 'package:duwitku/ui/features/analytics/analytics_screen.dart';
import 'package:duwitku/ui/features/auth/input_phone_screen.dart';
import 'package:duwitku/ui/features/auth/login_screen.dart';
import 'package:duwitku/ui/features/auth/register_screen.dart';
import 'package:duwitku/ui/features/auth/splash_screen.dart';
import 'package:duwitku/ui/features/budget/budget_settings_screen.dart';
import 'package:duwitku/ui/features/finance_hub/finance_hub_screen.dart';
import 'package:duwitku/ui/features/home/home_screen.dart';
import 'package:duwitku/ui/features/profile/edit_profile_screen.dart';
import 'package:duwitku/ui/features/profile/manage_categories_screen.dart';
import 'package:duwitku/ui/features/profile/notification_scheduler_screen.dart';
import 'package:duwitku/ui/features/profile/profile_screen.dart';
import 'package:duwitku/ui/features/shell/main_shell_screen.dart';
import 'package:duwitku/ui/features/transactions/import_csv_screen.dart';
import 'package:duwitku/ui/features/transactions/transaction_form_screen.dart';
import 'package:duwitku/ui/features/transactions/transaction_screen.dart';
import 'package:duwitku/ui/features/wallet/add_edit_wallet_group_screen.dart';
import 'package:duwitku/ui/features/wallet/add_edit_wallet_screen.dart';
import 'package:duwitku/ui/features/wallet/transfer_history_screen.dart';
import 'package:duwitku/ui/features/wallet/transfer_screen.dart';
import 'package:duwitku/ui/features/wallet/wallet_detail_screen.dart';
import 'package:duwitku/ui/features/wallet/wallet_group_screen.dart';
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
      GoRoute(
        path: '/',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: const SplashScreen()),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(path: '/main', redirect: (context, state) => '/home'),
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, navigationShell) {
          return NoTransitionPage(
            key: state.pageKey,
            child: MainShellScreen(navigationShell: navigationShell),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                builder: (context, state) => const TransactionScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/finance',
                builder: (context, state) => const FinanceHubScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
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
        path: '/batch_review',
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          final items = args['items'] as List<ReceiptItem>;
          final sourceType =
              args['sourceType'] as t.SourceType? ?? t.SourceType.receiptScan;
          final imageUrl = args['imageUrl'] as String?;
          return TransactionBatchReviewScreen(
            items: items,
            sourceType: sourceType,
            imageUrl: imageUrl,
          );
        },
      ),
      GoRoute(
        path: '/receipt_review',
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          final items = args['items'] as List<ReceiptItem>;
          final imageUrl = args['imageUrl'] as String?;
          return TransactionBatchReviewScreen(
            items: items,
            sourceType: t.SourceType.receiptScan,
            imageUrl: imageUrl,
          );
        },
      ),
      GoRoute(
        path: '/voice_input_review',
        builder: (context, state) {
          final items = state.extra as List<ReceiptItem>;
          return TransactionBatchReviewScreen(
            items: items,
            sourceType: t.SourceType.voiceInput,
          );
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
        path: '/transfer_history',
        builder: (context, state) => const TransferHistoryScreen(),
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
        path: '/notifications',
        builder: (context, state) => const NotificationSchedulerScreen(),
      ),
      GoRoute(
        path: '/import_csv',
        builder: (context, state) => const ImportCsvScreen(),
      ),
      GoRoute(
        path: '/analytics',
        builder: (context, state) => const AnalyticsScreen(),
      ),
      GoRoute(
        path: '/budget_settings',
        builder: (context, state) => const BudgetSettingsScreen(),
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
