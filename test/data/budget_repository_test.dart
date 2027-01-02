import 'package:duwitku/domain/models/budget.dart';
import 'package:duwitku/data/repositories/budget_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mock_supabase.dart';

Budget _budget({int id = 1}) {
  return Budget(
    id: id,
    userId: 'old-user',
    categoryId: 5,
    amountLimit: 500000,
    startDate: DateTime(2026, 2, 1),
    endDate: DateTime(2026, 2, 28),
  );
}

void main() {
  late SupabaseTestHarness harness;
  late BudgetRepository repository;

  setUp(() {
    harness = SupabaseTestHarness();
    repository = BudgetRepository(client: harness.client);
  });

  group('BudgetRepository authentication guards', () {
    setUp(() => harness.setUnauthenticated());

    test('throws when unauthenticated', () {
      expect(
        () => repository.streamBudgets(DateTime(2026, 2, 15)),
        throwsException,
      );
      expect(() => repository.createBudget(_budget()), throwsException);
    });
  });

  group('BudgetRepository queries and CRUD (BR-15)', () {
    setUp(() => harness.setAuthenticated('user-1'));

    test(
      'streamBudgets applies inclusive month overlap filters and cleans up channel',
      () async {
        final table = FakeSupabaseQueryBuilder(
          selectResult: [
            {
              'id': 7,
              'user_id': 'user-1',
              'category_id': 5,
              'amount_limit': 750000,
              'start_date': '2026-02-01',
              'end_date': '2026-02-28',
            },
          ],
        );
        harness.stubTable('budgets', table);

        final received = <List<Budget>>[];
        final sub = repository
            .streamBudgets(DateTime(2026, 2, 15))
            .listen(received.add);
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(received, hasLength(1));
        expect(received.first.single.id, 7);
        expect(received.first.single.amountLimit, 750000);

        final query = table.queries.single;
        expect(query.filters, contains('eq:user_id=user-1'));
        expect(
          query.filters,
          contains('lte:start_date=2026-02-28T23:59:59.999Z'),
        );
        expect(query.filters, contains('gte:end_date=2026-02-01'));
        expect(harness.channel.subscribed, isTrue);

        await sub.cancel();
        verify(() => harness.client.removeChannel(harness.channel)).called(1);
      },
    );

    test(
      'createBudget injects user_id, updateBudget and deleteBudget filter by id',
      () async {
        final table = FakeSupabaseQueryBuilder();
        harness.stubTable('budgets', table);

        await repository.createBudget(_budget());
        await repository.updateBudget(_budget(id: 12));
        await repository.deleteBudget(12);

        final inserted = table.insertedPayloads.single as Map<String, dynamic>;
        expect(inserted['user_id'], 'user-1');
        expect(table.queries[1].filters, contains('eq:id=12'));
        expect(table.deleteCount, 1);
        expect(table.queries[2].filters, contains('eq:id=12'));
      },
    );

    test(
      'streamBudgetsInRange applies server range filters and cleans up channel',
      () async {
        final table = FakeSupabaseQueryBuilder(
          selectResult: [
            {
              'id': 9,
              'user_id': 'user-1',
              'category_id': 3,
              'amount_limit': 1200000,
              'start_date': '2026-11-01',
              'end_date': '2026-11-30',
            },
          ],
        );
        harness.stubTable('budgets', table);

        final received = <List<Budget>>[];
        final sub = repository
            .streamBudgetsInRange(
              startDate: DateTime(2026, 8, 1),
              endDate: DateTime(2027, 1, 31),
            )
            .listen(received.add);
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(received, hasLength(1));
        expect(received.first.single.id, 9);

        final query = table.queries.single;
        expect(query.filters, contains('eq:user_id=user-1'));
        expect(
          query.filters,
          contains('lte:start_date=2027-01-31T23:59:59.999Z'),
        );
        expect(query.filters, contains('gte:end_date=2026-08-01'));
        expect(harness.channel.subscribed, isTrue);

        await sub.cancel();
        verify(() => harness.client.removeChannel(harness.channel)).called(1);
      },
    );

    test(
      'copyLatestBudgetsToMonth clones only latest prior month and skips existing categories',
      () async {
        final table = FakeSupabaseQueryBuilder(
          queuedSelectResults: [
            // Existing target month budgets (Jan 2027): category 1 already exists.
            [
              {
                'id': 50,
                'user_id': 'user-1',
                'category_id': 1,
                'amount_limit': 500000,
                'start_date': '2027-01-01',
                'end_date': '2027-01-31',
              },
            ],
            // Prior budgets ordered descending by end_date.
            [
              {
                'id': 41,
                'user_id': 'user-1',
                'category_id': 1,
                'amount_limit': 400000,
                'start_date': '2026-12-01',
                'end_date': '2026-12-31',
              },
              {
                'id': 42,
                'user_id': 'user-1',
                'category_id': 2,
                'amount_limit': 800000,
                'start_date': '2026-12-01',
                'end_date': '2026-12-31',
              },
              {
                'id': 43,
                'user_id': 'user-1',
                'category_id': 3,
                'amount_limit': 600000,
                'start_date': '2026-11-01',
                'end_date': '2026-11-30',
              },
            ],
          ],
        );
        harness.stubTable('budgets', table);

        final copied = await repository.copyLatestBudgetsToMonth(
          DateTime(2027, 1),
        );

        expect(copied, 1);
        final inserted =
            table.insertedPayloads.single as List<Map<String, dynamic>>;
        expect(inserted, hasLength(1));
        expect(inserted.single['user_id'], 'user-1');
        expect(inserted.single['category_id'], 2);
        expect(inserted.single['amount_limit'], 800000);
        expect(inserted.single['start_date'], '2027-01-01');
        expect(inserted.single['end_date'], '2027-01-31');
      },
    );

    test(
      'copyLatestBudgetsToMonth returns 0 when no prior budgets exist',
      () async {
        final table = FakeSupabaseQueryBuilder(
          queuedSelectResults: [const [], const []],
        );
        harness.stubTable('budgets', table);

        final copied = await repository.copyLatestBudgetsToMonth(
          DateTime(2027, 1),
        );
        expect(copied, 0);
        expect(table.insertedPayloads, isEmpty);
      },
    );

    test(
      'deleteBudgetsForMonth deletes overlapping rows via inFilter and returns 0 when empty',
      () async {
        final table = FakeSupabaseQueryBuilder(
          queuedSelectResults: [
            [
              {
                'id': 11,
                'user_id': 'user-1',
                'category_id': 1,
                'amount_limit': 500000,
                'start_date': '2027-01-01',
                'end_date': '2027-01-31',
              },
              {
                'id': 12,
                'user_id': 'user-1',
                'category_id': 2,
                'amount_limit': 700000,
                'start_date': '2027-01-01',
                'end_date': '2027-01-31',
              },
            ],
            const [],
          ],
        );
        harness.stubTable('budgets', table);

        final deleted = await repository.deleteBudgetsForMonth(
          DateTime(2027, 1),
        );
        expect(deleted, 2);
        expect(table.deleteCount, 1);
        expect(table.queries[1].filters, contains('eq:user_id=user-1'));
        expect(table.queries[1].filters, contains('in:id=[11,12]'));

        final deletedEmpty = await repository.deleteBudgetsForMonth(
          DateTime(2027, 2),
        );
        expect(deletedEmpty, 0);
        expect(table.deleteCount, 1);
      },
    );
  });
}
