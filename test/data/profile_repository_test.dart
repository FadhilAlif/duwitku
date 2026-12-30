import 'package:duwitku/domain/models/user_profile.dart';
import 'package:duwitku/data/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mock_supabase.dart';

void main() {
  late SupabaseTestHarness harness;
  late ProfileRepository repository;

  setUp(() {
    harness = SupabaseTestHarness();
    repository = ProfileRepository(client: harness.client);
  });

  group('ProfileRepository read operations', () {
    test(
      'getProfile parses row from maybeSingle and throws when null',
      () async {
        final foundTable = FakeSupabaseQueryBuilder(
          maybeSingleResult: {
            'id': 'user-1',
            'email': 'fadhil@example.com',
            'display_name': 'Fadhil',
            'phone_number': '628123456789',
            'default_wallet_id': 'w-1',
          },
          hasMaybeSingleResult: true,
        );
        harness.stubTable('profiles', foundTable);

        final profile = await repository.getProfile('user-1');
        expect(profile.id, 'user-1');
        expect(profile.phoneNumber, '628123456789');
        expect(foundTable.queries.single.maybeSingleCalled, isTrue);

        final emptyTable = FakeSupabaseQueryBuilder(
          maybeSingleResult: null,
          hasMaybeSingleResult: true,
        );
        harness.stubTable('profiles', emptyTable);

        await expectLater(
          repository.getProfile('missing-user'),
          throwsException,
        );
      },
    );

    test('getPhoneNumber returns phone string or null', () async {
      final withPhone = FakeSupabaseQueryBuilder(
        maybeSingleResult: {'phone_number': '628123456789'},
        hasMaybeSingleResult: true,
      );
      harness.stubTable('profiles', withPhone);
      expect(await repository.getPhoneNumber('user-1'), '628123456789');

      final noPhone = FakeSupabaseQueryBuilder(
        maybeSingleResult: null,
        hasMaybeSingleResult: true,
      );
      harness.stubTable('profiles', noPhone);
      expect(await repository.getPhoneNumber('user-1'), isNull);
    });
  });

  group('ProfileRepository write operations (BR-10)', () {
    test(
      'upsertPhoneNumber uses upsert with id, phone_number, optional fields, and updated_at',
      () async {
        final table = FakeSupabaseQueryBuilder();
        harness.stubTable('profiles', table);

        await repository.upsertPhoneNumber(
          userId: 'user-1',
          phoneNumber: '628123456789',
          email: 'fadhil@example.com',
          displayName: 'Fadhil',
        );

        final payload = table.upsertedPayloads.single as Map<String, dynamic>;
        expect(payload['id'], 'user-1');
        expect(payload['phone_number'], '628123456789');
        expect(payload['email'], 'fadhil@example.com');
        expect(payload['display_name'], 'Fadhil');
        expect(payload['updated_at'], isA<String>());
      },
    );

    test('updateProfile updates profile scoped by id', () async {
      final table = FakeSupabaseQueryBuilder();
      harness.stubTable('profiles', table);

      await repository.updateProfile(
        UserProfile(
          id: 'user-1',
          displayName: 'Nama Baru',
          phoneNumber: '628987654321',
          defaultWalletId: 'w-2',
        ),
      );

      final payload = table.updatedPayloads.single;
      expect(payload['display_name'], 'Nama Baru');
      expect(payload['phone_number'], '628987654321');
      expect(payload['default_wallet_id'], 'w-2');
      expect(table.queries.single.filters, contains('eq:id=user-1'));
    });
  });

  group('ProfileRepository.getProfileStream', () {
    test('skips empty emissions safely without throwing StateError', () async {
      final table = FakeSupabaseQueryBuilder(
        streamEvents: Stream.fromIterable([
          const <Map<String, dynamic>>[],
          [
            {
              'id': 'user-1',
              'email': 'fadhil@example.com',
              'display_name': 'Fadhil',
              'phone_number': '628123456789',
              'default_wallet_id': null,
            },
          ],
        ]),
      );
      harness.stubTable('profiles', table);

      final profiles = await repository.getProfileStream('user-1').toList();
      expect(profiles, hasLength(1));
      expect(profiles.single.id, 'user-1');
    });
  });
}
