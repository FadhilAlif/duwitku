/// Mode siklus anggaran bulanan yang dipilih pengguna.
enum BudgetCycleMode {
  recurringMonthly('recurring_monthly'),
  startFresh('start_fresh');

  const BudgetCycleMode(this.storageValue);

  final String storageValue;

  String get label => switch (this) {
    BudgetCycleMode.recurringMonthly => 'Berulang Tiap Bulan',
    BudgetCycleMode.startFresh => 'Mulai dari Awal',
  };

  String get shortLabel => switch (this) {
    BudgetCycleMode.recurringMonthly => 'Berulang tiap bulan',
    BudgetCycleMode.startFresh => 'Mulai dari awal',
  };

  String get badgeLabel => switch (this) {
    BudgetCycleMode.recurringMonthly => 'Otomatis',
    BudgetCycleMode.startFresh => 'Manual',
  };

  String get description => switch (this) {
    BudgetCycleMode.recurringMonthly =>
      'Batas anggaran bulan sebelumnya akan disalin otomatis saat memasuki bulan baru bila anggaran bulan ini masih kosong.',
    BudgetCycleMode.startFresh =>
      'Setiap bulan baru dimulai tanpa anggaran otomatis agar Anda bisa mengatur ulang batas dari awal.',
  };

  static BudgetCycleMode fromStorage(String? value) {
    return switch (value) {
      'recurring_monthly' => BudgetCycleMode.recurringMonthly,
      _ => BudgetCycleMode.startFresh,
    };
  }
}
