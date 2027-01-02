import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/utils/icon_helper.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/category_icon_badge.dart';
import 'package:duwitku/ui/features/profile/widgets/category_icon_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bottom sheet tambah/ubah kategori kustom dengan live preview, saran ikon otomatis,
/// pemilih ikon bergrup, dan guard BR-11.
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
  bool _hasManuallyPickedIcon = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.category != null;
    _hasManuallyPickedIcon = _isEditMode;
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

  void _onNameChanged(String value) {
    setState(() {
      if (!_isEditMode && !_hasManuallyPickedIcon) {
        final suggested = IconHelper.suggestForName(value);
        if (suggested != null) {
          _selectedIconName = suggested.key;
        }
      }
    });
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
    final isExpense = _selectedType == CategoryType.expense;
    final typedName = _nameController.text.trim();
    final previewSpec = IconHelper.resolveSpec(
      iconName: _selectedIconName,
      categoryName: typedName,
    );
    final typeAccent = isExpense ? colors.expense : colors.income;
    final typeBg = isExpense ? colors.expenseContainer : colors.incomeContainer;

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
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  key: const ValueKey('category_form_preview'),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.surfaceMuted.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: colors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      CategoryIconBadge(
                        iconName: _selectedIconName,
                        categoryName: typedName,
                        size: 52,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              typedName.isEmpty ? 'Nama Kategori' : typedName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.cardTitle(
                                context,
                                color: typedName.isEmpty
                                    ? colors.subtleText
                                    : colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: typeBg,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusPill,
                                    ),
                                  ),
                                  child: Text(
                                    isExpense ? 'Pengeluaran' : 'Pemasukan',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: typeAccent,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  '• Ikon: ${previewSpec.label}',
                                  style: AppTypography.caption(
                                    context,
                                    color: colors.subtleText,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SegmentedButton<CategoryType>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: typeBg,
                    selectedForegroundColor: typeAccent,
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
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  key: const ValueKey('category_name_field'),
                  controller: _nameController,
                  enabled: !_isSubmitting,
                  autofocus: !_isEditMode,
                  textInputAction: TextInputAction.done,
                  onChanged: _onNameChanged,
                  decoration: const InputDecoration(
                    labelText: 'Nama Kategori',
                    hintText: 'Mis. Jajan, Parkir, Bensin, Kopi',
                    prefixIcon: Icon(Icons.label_outline_rounded),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Nama tidak boleh kosong'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pilih Ikon',
                      style: AppTypography.cardTitle(
                        context,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    if (!_isEditMode && !_hasManuallyPickedIcon)
                      Text(
                        'Saran otomatis aktif',
                        style: AppTypography.caption(
                          context,
                          color: colorScheme.primary,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                CategoryIconPicker(
                  selectedIconName: _selectedIconName,
                  enabled: !_isSubmitting,
                  onSelected: (key) => setState(() {
                    _selectedIconName = key;
                    _hasManuallyPickedIcon = true;
                  }),
                ),
                const SizedBox(height: AppSpacing.lg),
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
                        key: const ValueKey('category_submit_button'),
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
