/// Pintasan aksi cepat yang tersedia pada Beranda dan modal "Lainnya".
enum HomeQuickShortcut {
  addTransaction(
    id: 'add_transaction',
    label: 'Catat',
    route: '/transaction_form',
  ),
  transfer(id: 'transfer', label: 'Transfer', route: '/transfer'),
  budget(id: 'budget', label: 'Anggaran', financeHubTab: 1),
  wallet(id: 'wallet', label: 'Dompet', financeHubTab: 2),
  analytics(id: 'analytics', label: 'Analitik', financeHubTab: 0),
  categories(id: 'categories', label: 'Kategori', route: '/manage_categories'),
  scanReceipt(id: 'scan_receipt', label: 'Scan Struk', route: '/scan_struk'),
  voiceInput(id: 'voice_input', label: 'Suara', route: '/voice_input'),
  aiAssistant(id: 'ai_assistant', label: 'Asisten AI', route: '/chat_prompt'),
  transferHistory(
    id: 'transfer_history',
    label: 'Riwayat',
    route: '/transfer_history',
  ),
  walletGroups(
    id: 'wallet_groups',
    label: 'Grup Dompet',
    route: '/wallet_groups',
  ),
  importCsv(id: 'import_csv', label: 'Import CSV', route: '/import_csv'),
  notifications(
    id: 'notifications',
    label: 'Pengingat',
    route: '/notifications',
  );

  const HomeQuickShortcut({
    required this.id,
    required this.label,
    this.route,
    this.financeHubTab,
  });

  final String id;
  final String label;
  final String? route;
  final int? financeHubTab;

  /// Jumlah pintasan yang ditampilkan di samping tombol "Lainnya" pada Beranda.
  static const int pinnedCount = 3;

  /// Urutan pintasan bawaan Beranda.
  static const List<HomeQuickShortcut> defaultPinned = [
    HomeQuickShortcut.addTransaction,
    HomeQuickShortcut.transfer,
    HomeQuickShortcut.budget,
  ];

  static HomeQuickShortcut? fromId(String id) {
    final trimmed = id.trim();
    for (final shortcut in values) {
      if (shortcut.id == trimmed) return shortcut;
    }
    return null;
  }

  /// Menormalisasi daftar ID tersimpan menjadi tepat [pinnedCount] pintasan unik valid.
  static List<HomeQuickShortcut> normalizePinnedIds(List<String>? rawIds) {
    final result = <HomeQuickShortcut>[];
    if (rawIds != null) {
      for (final rawId in rawIds) {
        final shortcut = fromId(rawId);
        if (shortcut != null && !result.contains(shortcut)) {
          result.add(shortcut);
          if (result.length == pinnedCount) return result;
        }
      }
    }
    for (final fallback in defaultPinned) {
      if (!result.contains(fallback)) {
        result.add(fallback);
        if (result.length == pinnedCount) return result;
      }
    }
    return result;
  }
}
