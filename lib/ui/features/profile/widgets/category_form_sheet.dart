import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bottom sheet tambah/ubah kategori kustom dengan guard BR-11 dan pemilih ikon.
class CategoryFormSheet extends ConsumerStatefulWidget {
  const CategoryFormSheet({super.key, this.category});

  final Category? category;

  @override
  ConsumerState<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends ConsumerState<CategoryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late CategoryType _selectedType;
  late String _selectedIconName;
  bool _isEditMode = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.category != null;
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _selectedType = widget.category?.type ?? CategoryType.expense;
    _selectedIconName = widget.category?.iconName?.trim().isNotEmpty == true
        ? widget.category!.iconName!
        : 'category';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return; // BR-11: anti double-submit
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final repo = ref.read(categoryRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final colors = context.duwitkuColors;
    final errorColor = Theme.of(context).colorScheme.error;
    final trimmedName = _nameController.text.trim();

    try {
      if (_isEditMode) {
        await repo.updateCategory(
          Category(
            id: widget.category!.id,
            name: trimmedName,
            type: _selectedType,
            userId: widget.category!.userId,
            isDefault: widget.category!.isDefault,
            iconName: _selectedIconName,
          ),
        );
      } else {
        await repo.createCategory(
          Category(
            id: 0,
            name: trimmedName,
            type: _selectedType,
            iconName: _selectedIconName,
          ),
        );
      }

      ref.invalidate(categoriesStreamProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Kategori berhasil ${_isEditMode ? 'diperbarui' : 'disimpan'}',
          ),
          backgroundColor: colors.income,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: errorColor),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.duwitkuColors;
    final icons = IconHelper.getAllIcons();
    final isExpense = _selectedType == CategoryType.expense;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isEditMode ? 'Ubah Kategori' : 'Kategori Baru',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SegmentedButton<CategoryType>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: isExpense
                        ? colors.expenseContainer
                        : colors.incomeContainer,
                    selectedForegroundColor: isExpense
                        ? colors.expense
                        : colors.income,
                  ),
                  segments: const [
                    ButtonSegment(
                      value: CategoryType.expense,
                      label: Text('Pengeluaran'),
                      icon: Icon(Icons.arrow_upward_rounded, size: 16),
                    ),
                    ButtonSegment(
                      value: CategoryType.income,
                      label: Text('Pemasukan'),
                      icon: Icon(Icons.arrow_downward_rounded, size: 16),
                    ),
                  ],
                  selected: {_selectedType},
                  onSelectionChanged: _isSubmitting
                      ? null
                      : (selection) =>
                            setState(() => _selectedType = selection.first),
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _nameController,
                  enabled: !_isSubmitting,
                  autofocus: !_isEditMode,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Nama Kategori',
                    hintText: 'Mis. Kopi, Freelance, Transport',
                    prefixIcon: Icon(Icons.label_outline_rounded),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Nama tidak boleh kosong'
                      : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Pilih Ikon',
                  style: AppTypography.cardTitle(
                    context,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 52,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: icons.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final entry = icons[index];
                      final isSelected = entry.key == _selectedIconName;
                      return InkWell(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                        onTap: _isSubmitting
                            ? null
                            : () =>
                                  setState(() => _selectedIconName = entry.key),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colorScheme.primaryContainer
                                : colors.surfaceMuted,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                            border: Border.all(
                              color: isSelected
                                  ? colorScheme.primary
                                  : colors.cardBorder,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Icon(
                            entry.value,
                            size: 22,
                            color: isSelected
                                ? colorScheme.primary
                                : colors.subtleText,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSubmitting
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton(
                        onPressed: _isSubmitting ? null : _submit,
                        child: _isSubmitting
                            ? SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colorScheme.onPrimary,
                                ),
                              )
                            : const Text('Simpan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
