import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/models/category.dart';
import 'package:duwitku/repositories/category_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(client: ref.watch(supabaseClientProvider));
});

final categoriesStreamProvider = StreamProvider.autoDispose<List<Category>>((
  ref,
) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const <Category>[]);

  final categoryRepository = ref.watch(categoryRepositoryProvider);
  return categoryRepository.streamCategories();
});
