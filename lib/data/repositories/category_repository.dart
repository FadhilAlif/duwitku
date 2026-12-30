import 'dart:async';

import 'package:duwitku/core/utils/supabase_realtime_stream.dart';
import 'package:duwitku/domain/models/category.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CategoryRepository {
  CategoryRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Stream<List<Category>> streamCategories() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    return createRealtimeQueryStream<List<Category>>(
      client: _client,
      channelName: 'categories_$userId',
      subscriptions: const [RealtimeTableSubscription(table: 'categories')],
      fetcher: () => _fetchCategories(userId),
    );
  }

  Future<List<Category>> getCategories() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }
    return _fetchCategories(userId);
  }

  Future<List<Category>> _fetchCategories(String userId) async {
    // Ambil kategori milik user atau kategori bawaan (is_default = true & user_id IS NULL)
    final response = await _client
        .from('categories')
        .select()
        .or('user_id.eq.$userId,and(is_default.eq.true,user_id.is.null)')
        .order('id', ascending: false);

    return (response as List)
        .map((map) => Category.fromJson(map as Map<String, dynamic>))
        .toList();
  }

  Future<void> createCategory(Category category) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna tidak terautentikasi');
    }

    final data = category.toJson();
    data['user_id'] = userId;

    await _client.from('categories').insert(data);
  }

  Future<void> updateCategory(Category category) async {
    // Prevent updating default categories
    if (category.isDefault) {
      throw Exception('Tidak dapat memperbarui kategori bawaan');
    }

    await _client
        .from('categories')
        .update(category.toJson())
        .eq('id', category.id);
  }

  Future<void> deleteCategory(int id) async {
    // Check if it's a default category before deleting
    final response = await _client
        .from('categories')
        .select('is_default')
        .eq('id', id)
        .single();

    if (response['is_default'] == true) {
      throw Exception('Tidak dapat menghapus kategori bawaan');
    }

    await _client.from('categories').delete().eq('id', id);
  }
}
