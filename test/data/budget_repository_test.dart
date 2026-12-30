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
  });
}
