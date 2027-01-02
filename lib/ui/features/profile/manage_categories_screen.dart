import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/features/profile/widgets/category_form_sheet.dart';
import 'package:duwitku/ui/features/profile/widgets/category_list_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _CategoryFilter { all, expense, income }

class ManageCategoriesScreen extends ConsumerStatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  ConsumerState<ManageCategoriesScreen> createState() =>
      _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState
    extends ConsumerState<ManageCategoriesScreen> {
  _CategoryFilter _filter = _CategoryFilter.all;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCategoryModal(BuildContext context, [Category? category]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: CategoryFormSheet(category: category),
      ),
    );
  }

  bool _matchesQuery(Category category, String normalizedQuery) {
    if (normalizedQuery.isEmpty) return true;
    final spec = IconHelper.resolveSpec(
      iconName: category.iconName,
      categoryName: category.name,
    );
    return category.name.toLowerCase().contains(normalizedQuery) ||
        spec.label.toLowerCase().contains(normalizedQuery);
  }

  Future<void> _deleteCategory(BuildContext context, Category category) async {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kategori'),
        content: Text(
          'Apakah Anda yakin ingin menghapus "${category.name}"?\nTindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ref.read(categoryRepositoryProvider).deleteCategory(category.id);
      ref.invalidate(categoriesStreamProvider);
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Kategori berhasil dihapus'),
          backgroundColor: colors.income,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus: $e'),
          backgroundColor: colorScheme.error,
        ),
      );
    }
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.duwitkuColors;
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(title: const Text('Kelola Kategori'), centerTitle: true),
      body: categoriesAsync.when(
        data: (categories) {
          if (categories.isEmpty) {
            return EmptyCategoriesView(
              onAdd: () => _showCategoryModal(context),
            );
          }

          final normalizedQuery = _searchQuery.trim().toLowerCase();
          final totalExpense = categories
              .where((c) => c.type == CategoryType.expense)
              .length;
          final totalIncome = categories
              .where((c) => c.type == CategoryType.income)
              .length;
          final totalCustom = categories.where((c) => !c.isDefault).length;

          final expenseCategories = categories
              .where(
                (c) =>
                    c.type == CategoryType.expense &&
                    _matchesQuery(c, normalizedQuery),
              )
              .toList();
          final incomeCategories = categories
              .where(
                (c) =>
                    c.type == CategoryType.income &&
                    _matchesQuery(c, normalizedQuery),
              )
              .toList();

          final showExpense =
              _filter == _CategoryFilter.all ||
              _filter == _CategoryFilter.expense;
          final showIncome =
              _filter == _CategoryFilter.all ||
              _filter == _CategoryFilter.income;
          final visibleExpense = showExpense
              ? expenseCategories
              : const <Category>[];
          final visibleIncome = showIncome
              ? incomeCategories
              : const <Category>[];
          final noResults = visibleExpense.isEmpty && visibleIncome.isEmpty;

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              96,
            ),
            children: [
              CategorySummaryBanner(
                totalCount: categories.length,
                expenseCount: totalExpense,
                incomeCount: totalIncome,
                customCount: totalCustom,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const ValueKey('category_search_field'),
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Cari kategori (mis. Makan, Jajan, Parkir)...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: _clearSearch,
                        ),
                  filled: true,
                  fillColor: colors.surfaceElevated,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    borderSide: BorderSide(color: colors.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    borderSide: BorderSide(color: colors.cardBorder),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterPill(
                      label: 'Semua',
                      selected: _filter == _CategoryFilter.all,
                      onTap: () =>
                          setState(() => _filter = _CategoryFilter.all),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _FilterPill(
                      label: 'Pengeluaran',
                      selected: _filter == _CategoryFilter.expense,
                      onTap: () =>
                          setState(() => _filter = _CategoryFilter.expense),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _FilterPill(
                      label: 'Pemasukan',
                      selected: _filter == _CategoryFilter.income,
                      onTap: () =>
                          setState(() => _filter = _CategoryFilter.income),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (noResults)
                EmptyCategorySearchView(
                  query: _searchQuery.trim(),
                  onReset: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                      _filter = _CategoryFilter.all;
                    });
                  },
                )
              else ...[
                if (visibleExpense.isNotEmpty) ...[
                  CategorySectionHeader(
                    title: 'Pengeluaran',
                    count: visibleExpense.length,
                    accent: colors.expense,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  CategoryGroupCard(
                    categories: visibleExpense,
                    onEdit: (cat) => _showCategoryModal(context, cat),
                    onDelete: (cat) => _deleteCategory(context, cat),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (visibleIncome.isNotEmpty) ...[
                  CategorySectionHeader(
                    title: 'Pemasukan',
                    count: visibleIncome.length,
                    accent: colors.income,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  CategoryGroupCard(
                    categories: visibleIncome,
                    onEdit: (cat) => _showCategoryModal(context, cat),
                    onDelete: (cat) => _deleteCategory(context, cat),
                  ),
                ],
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text('Gagal memuat kategori: $err'),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCategoryModal(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Kategori'),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      selectedColor: colorScheme.primaryContainer,
      backgroundColor: colors.surfaceMuted,
      labelStyle: AppTypography.caption(
        context,
        color: selected ? colorScheme.primary : colors.subtleText,
      ).copyWith(fontWeight: FontWeight.w700),
      shape: const StadiumBorder(),
      side: BorderSide(
        color: selected ? colorScheme.primary : colors.cardBorder,
      ),
    );
  }
}
