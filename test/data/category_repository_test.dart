import 'package:duwitku/domain/models/category.dart';
import 'package:duwitku/data/repositories/category_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mock_supabase.dart';

Category _category({int id = 1, bool isDefault = false}) {
  return Category(
    id: id,
    userId: isDefault ? null : 'user-1',
    name: isDefault ? 'Makan' : 'Hobi',
    type: CategoryType.expense,
    iconName: 'fastfood',
    isDefault: isDefault,
  );
}

void main() {
  late SupabaseTestHarness harness;
  late CategoryRepository repository;

  setUp(() {
    harness = SupabaseTestHarness();
    repository = CategoryRepository(client: harness.client);
  });

  group('CategoryRepository authentication guards', () {
    setUp(() => harness.setUnauthenticated());

    test('throws on unauthenticated read/write calls', () {
      expect(() => repository.streamCategories(), throwsException);
      expect(() => repository.getCategories(), throwsException);
      expect(() => repository.createCategory(_category()), throwsException);
    });
  });

  group('CategoryRepository queries and realtime stream', () {
    setUp(() => harness.setAuthenticated('user-1'));

    test(
      'getCategories and streamCategories use server-side OR filter and Realtime cleanup',
      () async {
        final table = FakeSupabaseQueryBuilder(
          selectResult: [
            {
              'id': 2,
              'user_id': 'user-1',
              'name': 'Kustom',
              'type': 'expense',
              'icon_name': 'star',
              'is_default': false,
            },
            {
              'id': 1,
              'user_id': null,
              'name': 'Bawaan',
              'type': 'income',
              'icon_name': 'paid',
              'is_default': true,
            },
          ],
        );
        harness.stubTable('categories', table);

        final list = await repository.getCategories();
        expect(list, hasLength(2));
        expect(
          table.queries.first.filters,
          contains(
            'or:user_id.eq.user-1,and(is_default.eq.true,user_id.is.null)',
          ),
        );
        expect(table.queries.first.orders, ['id:desc']);

        final sub = repository.streamCategories().listen((_) {});
        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(harness.channel.subscribed, isTrue);

        await sub.cancel();
        verify(() => harness.client.removeChannel(harness.channel)).called(1);
      },
    );

    test('createCategory injects user_id before insert', () async {
      final table = FakeSupabaseQueryBuilder();
      harness.stubTable('categories', table);

      await repository.createCategory(_category());
      final inserted = table.insertedPayloads.single as Map<String, dynamic>;
      expect(inserted['user_id'], 'user-1');
    });
  });

  group('CategoryRepository default category protection (BR-09)', () {
    setUp(() => harness.setAuthenticated('user-1'));

    test(
      'blocks updating default category and allows updating custom category',
      () async {
        final table = FakeSupabaseQueryBuilder();
        harness.stubTable('categories', table);

        await expectLater(
          repository.updateCategory(_category(id: 1, isDefault: true)),
          throwsException,
        );
        expect(table.updatedPayloads, isEmpty);

        await repository.updateCategory(_category(id: 9, isDefault: false));
        expect(table.updatedPayloads, hasLength(1));
        expect(table.queries.single.filters, contains('eq:id=9'));
      },
    );

    test(
      'blocks deleting default category and deletes custom category',
      () async {
        final defaultTable = FakeSupabaseQueryBuilder(
          singleResult: {'is_default': true},
          hasSingleResult: true,
        );
        harness.stubTable('categories', defaultTable);

        await expectLater(repository.deleteCategory(1), throwsException);
        expect(defaultTable.deleteCount, 0);

        final customTable = FakeSupabaseQueryBuilder(
          singleResult: {'is_default': false},
          hasSingleResult: true,
        );
        harness.stubTable('categories', customTable);

        await repository.deleteCategory(9);
        expect(customTable.deleteCount, 1);
        expect(customTable.queries.last.filters, contains('eq:id=9'));
      },
    );
  });
}
