# Duwitku 💰

Duwitku is a comprehensive personal finance management application built with **Flutter**. It is designed to help users effortlessly track expenses, manage budgets, and gain valuable insights into their financial habits through a modern and intuitive interface.

## 📱 Screenshots

<div align="center">
  <img src="assets/screenshots/dashboard.jpg" width="200" alt="Dashboard">
  <img src="assets/screenshots/smart-overview.jpg" width="200" alt="Smart Overview">
  <img src="assets/screenshots/transaction.jpg" width="200" alt="Transactions">
  <img src="assets/screenshots/multi-wallet.jpg" width="200" alt="Multi-Wallet">
</div>

<div align="center">
  <img src="assets/screenshots/category.jpg" width="200" alt="Categories">
  <img src="assets/screenshots/budget.jpg" width="200" alt="Budget Planning">
  <img src="assets/screenshots/chart.jpg" width="200" alt="Analytics Charts">
  <img src="assets/screenshots/filter.jpg" width="200" alt="Transaction Filter">
</div>

<div align="center">
  <img src="assets/screenshots/profile.jpg" width="200" alt="User Profile">
  <img src="assets/screenshots/export.jpg" width="200" alt="Export Data">
</div>

## ✨ Key Features (v4.0)

- **📊 Smart Dashboard**: Overview of total active assets, monthly cashflow, 7-day activity chart, and recent transactions with Skeletonizer loading & balance visibility toggle.
- **💼 Multi-Wallet & Transfers**: Manage Bank, Cash, E-Wallet, and Investment wallets, wallet groups, atomic **Transfer Dana** with notes, and dedicated **Transfer History** (`wallet_transfers`).
- **💸 Transaction Management & Import CSV**: Record income/expenses with categories, server-filtered history, search & advanced filters, swipe edit/delete with rollback, and **Import CSV** (Duwitku & external formats).
- **🧾 Receipt Scanning (AI OCR)**: Scan receipts via camera/gallery with safe OCR-before-upload flow and unified **Batch Review** screen.
- **🎤 Voice Input (AI Speech)**: Record multiple transactions naturally in Bahasa Indonesia via `speech_to_text`.
- **🤖 AI Financial Assistant (Audit, Roasting & BYOK)**: Interactive chat (`/chat_prompt`) with 3 personas (**Asisten**, **Audit**, **Roasting**), privacy-safe financial context injection, and support for **Duwitku Cloud Edge Functions** or **Bring Your Own Key (Gemini / Claude)** stored encrypted via `flutter_secure_storage`.
- **💰 Budget Planning**: Monthly category budgets with inclusive date overlap, calendar-day remaining badge, gauge summary, and per-category progress bars.
- **📈 Visual Analytics**: Modular analytics dashboard (`fl_chart`) with daily/weekly trends, donut category breakdown, top transactions, month-over-month comparison, and no-spend days.
- **🔔 Custom Multi-Schedule Notifications**: Create multiple local reminders with custom title/message, time, repeating weekdays, per-schedule toggle, and local timezone support (`flutter_timezone`).
- **🏦 Finance Hub**: Centralized hub with segmented pill tabs for **Analitik**, **Anggaran**, and **Dompet**.
- **🔐 Secure Authentication & Onboarding**: Email/Password login, **Forgot Password** reset flow, Google Sign-In, WhatsApp Bot phone onboarding (`628...` normalization), and auth-scoped Riverpod state reset (`BR-16`).
- **🎨 Design System v4 & Theme Switcher**: Finora × Olivo Deep Emerald palette, bundled `PlusJakartaSans` typography, persistent **Light / Dark / System** mode, and docked 5-slot navigation bar with centered `+`.
- **📤 Data Export**: Export filtered transactions to **CSV** and **PDF** via `share_plus`.
- **☁️ Cloud Sync**: Real-time Supabase subscriptions (zero polling), RLS isolation, and atomic PostgreSQL RPC balance mutations.

## 🛠 Tech Stack

- **Framework**: [Flutter](https://flutter.dev/) (Dart `^3.9.2`)
- **Backend & Auth**: [Supabase](https://supabase.com/) (PostgreSQL + RLS + Realtime + Storage + Atomic RPC + Edge Functions Deno/TS)
- **State Management & DI**: [Riverpod 3](https://riverpod.dev/) (`flutter_riverpod`)
- **Routing**: [GoRouter v17](https://pub.dev/packages/go_router) (`StatefulShellRoute.indexedStack`)
- **HTTP Client**: [Dio](https://pub.dev/packages/dio)
- **UI & Visualization**: `flex_color_scheme`, `fl_chart`, `flutter_slidable`, `skeletonizer`, `grouped_list`, `sign_in_button`, bundled `PlusJakartaSans`
- **AI & Speech**: Supabase Edge Functions (Gemini 2.5 Flash), BYOK direct Gemini & Anthropic Claude APIs, `speech_to_text`
- **Notifications, Storage & Files**: `flutter_local_notifications`, `flutter_timezone`, `timezone`, `flutter_secure_storage`, `shared_preferences`, `file_picker`, `camera`, `image_picker`, `flutter_image_compress`, `csv`, `pdf`, `share_plus`, `package_info_plus`
- **Testing**: `flutter_test`, `mocktail`

## 🏗️ System Architecture (v4.0)

Duwitku implements a multi-platform ecosystem connecting the Flutter mobile app and **WhatsApp Bot (`duwitku-bot`)** through the same Supabase PostgreSQL backend:

```text
┌──────────────────────────────────────────────────────────────────────┐
│                           User Interfaces                            │
├──────────────────────────────────────────────────────────────────────┤
│  📱 Flutter Mobile App (v4.0)      │  💬 WhatsApp Bot (duwitku-bot)  │
│  - Layered + Feature-First         │  - WAHA API Integration         │
│  - Scan Struk, Voice & Chat AI     │  - Natural Language Input       │
│  - Optional BYOK (Gemini / Claude) │  - AI Auto-Categorization       │
└────────────┬───────────────────────┴────────────────┬────────────────┘
             │                                        │
             ▼                                        ▼
    ┌────────────────────────────────────────────────────────────┐
    │                Supabase Backend (BaaS)                     │
    ├────────────────────────────────────────────────────────────┤
    │  🗄️  PostgreSQL + RLS + 5 Atomic Balance RPCs              │
    │  🔐 Auth (Email/Password + Reset + Google OAuth)           │
    │  📦 Storage (`duwitku-receipt`)                            │
    │  🔄 Realtime Subscriptions                                 │
    │  ⚡ Edge Functions (`analyze-receipt`, `analyze-voice`,    │
    │     `ai-chat`) — keeps server `GEMINI_API_KEY` secret      │
    └────────────┬───────────────────────────────────────────────┘
                 │
                 ▼
    ┌────────────────────────────────────────────────────────────┐
    │                    External Services                       │
    ├────────────────────────────────────────────────────────────┤
    │  🤖 Google Gemini AI (Server Edge Function & BYOK)         │
    │  🧠 Anthropic Claude API (Optional BYOK in-app)            │
    │  🔑 Google OAuth (Social Sign-In)                          │
    └────────────────────────────────────────────────────────────┘
```

## 📂 Project Structure

```text
duwitku/
├── supabase/
│   ├── migrations/              # Baseline schema, wallet_transfers & 5 atomic RPCs
│   └── functions/               # analyze-receipt, analyze-voice, ai-chat (+ _shared/)
├── .github/workflows/ci.yml     # Automated flutter analyze & flutter test
├── lib/
│   ├── main.dart
│   ├── core/                    # Config, auth-scoped providers, GoRouter, utils
│   ├── domain/                  # Immutable models & pure Dart calculators/importers
│   ├── data/                    # Repositories (DI) & services (AiProxy, AiChat, SecureStorage, Notifications, Prefs)
│   └── ui/
│       ├── core/                # Theme (AppTheme, DuwitkuColors, AppTypography, AppSpacing) & shared widgets
│       └── features/            # auth, shell, home, transactions, finance_hub, analytics, budget, wallet, ai_input, profile
└── test/                        # domain/, data/, models/, ui/
```

## 🗄️ Database Schema (Actual + Additive v4)

All tables enforce Row Level Security (RLS) scoped to `auth.uid()`:

- **`profiles`**: `id (UUID PK -> auth.users)`, `email`, `display_name`, `phone_number` (`628...`), `default_wallet_id (UUID)`, `updated_at`
- **`wallets`**: `id (UUID PK)`, `user_id`, `name`, `initial_balance (NUMERIC)`, `type ('bank' | 'cash' | 'e_wallet' | 'investment' | 'other')`, `is_active`, `created_at`
- **`wallet_groups` & `wallet_group_members`**: grouping wallets for combined balance monitoring
- **`categories`**: `id (BIGINT PK)`, `user_id (NULL for default)`, `name`, `type ('income' | 'expense')`, `icon_name`, `is_default`
- **`transactions`**: `id (UUID PK)`, `user_id`, `category_id`, `wallet_id`, `amount (> 0)`, `transaction_date`, `type`, `description`, `source_type`, `receipt_image_url`
- **`budgets`**: `id (BIGINT PK)`, `user_id`, `category_id`, `amount_limit (> 0)`, `start_date`, `end_date`
- **`wallet_transfers` *(additive v4)***: `id (UUID PK)`, `user_id`, `from_wallet_id`, `to_wallet_id`, `amount (> 0)`, `note`, `created_at`

**Atomic PostgreSQL RPCs** (`supabase/migrations/202612300003_atomic_rpcs.sql`):
- `create_transaction_atomic`
- `update_transaction_atomic`
- `delete_transaction_atomic`
- `create_transactions_batch_atomic`
- `transfer_funds_atomic`

*(No DB balance trigger is installed so `duwitku-bot` never suffers double-deduction.)*

## 💬 WhatsApp Bot Integration

Duwitku extends beyond mobile with **[duwitku-bot](https://github.com/FadhilAlif/duwitku-bot)** powered by WAHA, Hono.js, and Gemini AI 2.5 Flash:

```text
User:
Expenses
Mie ayam 15000
bensin 50k
kopi 12k
Bot: ✅ 3 transactions recorded and categorized!

Income
User: "duwitku Gajian 5000000"
Bot: ✅ Income recorded: Rp 5,000,000
```

## 🔌 API Integrations

- **Supabase**: Auth, PostgreSQL + RLS, Realtime, Storage (`duwitku-receipt`), Atomic RPCs, and Edge Functions.
- **Google Gemini AI**: Server-side via Supabase Edge Functions (`analyze-receipt`, `analyze-voice`, `ai-chat`) or optional client-side BYOK (encrypted locally via `flutter_secure_storage`).
- **Anthropic Claude AI**: Optional client-side BYOK directly from the AI Financial Assistant screen (encrypted locally, never sent to Duwitku servers).
- **Google Sign-In**: OAuth 2.0 social authentication.

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`^3.9.2`)
- Supabase Project
- Google Cloud Console OAuth Client ID (for Google Sign-In)
- Google AI Studio API Key (for Supabase Edge Functions **or** in-app BYOK)

### Installation

1. **Clone & install dependencies**

   ```bash
   git clone https://github.com/FadhilAlif/duwitku.git
   cd duwitku
   flutter pub get
   ```

2. **Client Environment Configuration** ⚠️ **IMPORTANT**

   Copy `.env.example` to `.env` (never commit `.env`):

   ```env
   SUPABASE_URL=your_supabase_project_url
   SUPABASE_ANON_KEY=your_supabase_anon_key
   GOOGLE_CLIENT_ID=your_google_oauth_client_id
   ```

   > `GEMINI_API_KEY` is **not** bundled in the mobile app (`BR-13`). Configure it as a Supabase Edge Function secret for server AI, or add your own Gemini/Claude key inside **Asisten AI → Pengaturan Provider (BYOK)**.

3. **Database Migrations & Edge Functions**

   See [`supabase/README.md`](supabase/README.md) to run `supabase/migrations/` (`0001`–`0003`) and deploy the Edge Functions:

   ```bash
   supabase secrets set GEMINI_API_KEY=your_gemini_api_key
   supabase functions deploy analyze-receipt
   supabase functions deploy analyze-voice
   supabase functions deploy ai-chat
   ```

4. **Run & Verify**

   ```bash
   flutter analyze
   flutter test
   flutter run
   ```

## 📦 Build & Deployment

### Android

Release builds automatically enable R8 minification & resource shrinking using `android/app/proguard-rules.pro`. To sign with a release keystore, create an uncommitted `android/key.properties` file (`keyAlias`, `keyPassword`, `storeFile`, `storePassword`); otherwise Gradle falls back to the debug key for local testing.

```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS

Before an iOS release build, uncomment and fill `GIDClientID` and `CFBundleURLTypes` in `ios/Runner/Info.plist`.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Fadhil Alif**

- GitHub: [@FadhilAlif](https://github.com/FadhilAlif)
- LinkedIn: [Fadhil Alif](https://www.linkedin.com/in/fadhilalif/)

## 🙏 Acknowledgments

- [Flutter Team](https://flutter.dev) for the amazing framework
- [Supabase](https://supabase.com) for the powerful backend platform
- [Google AI](https://ai.google.dev/) for Gemini AI capabilities
- All open-source contributors whose packages made this project possible

## 📞 Support

If you encounter any issues or have questions:

- 🐛 [Report a Bug](https://github.com/FadhilAlif/duwitku/issues)
- 💡 [Request a Feature](https://github.com/FadhilAlif/duwitku/issues)

## 🤝 Contributing

Contributions are welcome! If you have any ideas, suggestions, or bug reports, please open an issue or submit a pull request.
