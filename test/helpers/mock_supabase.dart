import 'dart:async';

import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockGoTrueClient extends Mock implements GoTrueClient {}

class MockUser extends Mock implements User {}

class MockSession extends Mock implements Session {}

/// Rekaman langganan Supabase Realtime yang didaftarkan oleh repository.
class RecordedRealtimeSub {
  RecordedRealtimeSub({
    required this.event,
    required this.schema,
    required this.table,
    required this.filter,
    required this.callback,
  });

  final PostgresChangeEvent event;
  final String? schema;
  final String? table;
  final PostgresChangeFilter? filter;
  final void Function(PostgresChangePayload payload) callback;
}

class FakeRealtimeChannel extends Fake implements RealtimeChannel {
  final List<RecordedRealtimeSub> subscriptions = [];
  bool subscribed = false;

  @override
  RealtimeChannel onPostgresChanges({
    required PostgresChangeEvent event,
    String? schema,
    String? table,
    PostgresChangeFilter? filter,
    required void Function(PostgresChangePayload payload) callback,
  }) {
    subscriptions.add(
      RecordedRealtimeSub(
        event: event,
        schema: schema,
        table: table,
        filter: filter,
        callback: callback,
      ),
    );
    return this;
  }

  @override
  RealtimeChannel subscribe([
    void Function(RealtimeSubscribeStatus status, Object? error)? callback,
    Duration? timeout,
  ]) {
    subscribed = true;
    return this;
  }

  /// Mensimulasikan event perubahan PostgreSQL untuk memicu listener refetch.
  void triggerChange({
    PostgresChangeEvent event = PostgresChangeEvent.insert,
    String schema = 'public',
    String table = 'transactions',
  }) {
    for (final sub in subscriptions) {
      if (sub.event == PostgresChangeEvent.all || sub.event == event) {
        sub.callback(
          PostgresChangePayload(
            eventType: event,
            schema: schema,
            table: table,
            newRecord: const {},
            oldRecord: const {},
            commitTimestamp: DateTime.utc(2026, 12, 30),
            errors: null,
          ),
        );
      }
    }
  }
}

/// Rekaman panggilan filter/order/limit pada satu query PostgREST.
class RecordedQuery {
  RecordedQuery(this.operation, {this.columns});

  final String operation;
  final String? columns;
  final List<String> filters = [];
  final List<String> orders = [];
  int? limitValue;
  bool singleCalled = false;
  bool maybeSingleCalled = false;
}

class FakePostgrestTransformBuilder<T> extends Fake
    implements PostgrestTransformBuilder<T> {
  FakePostgrestTransformBuilder(
    this._resolver, {
    RecordedQuery? query,
    Object? singleValue,
    bool hasSingleOverride = false,
  }) : query = query ?? RecordedQuery('unknown'),
       _singleValue = singleValue,
       _hasSingleOverride = hasSingleOverride;

  final Future<T> Function() _resolver;
  final RecordedQuery query;
  final Object? _singleValue;
  final bool _hasSingleOverride;

  @override
  PostgrestTransformBuilder<T> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    query.orders.add('$column:${ascending ? 'asc' : 'desc'}');
    return this;
  }

  @override
  PostgrestTransformBuilder<T> limit(int count, {String? referencedTable}) {
    query.limitValue = count;
    return this;
  }

  @override
  PostgrestTransformBuilder<PostgrestMap> single() {
    query.singleCalled = true;
    return FakePostgrestTransformBuilder<PostgrestMap>(() async {
      if (_hasSingleOverride) {
        if (_singleValue == null) {
          throw StateError('No row returned from single()');
        }
        return _singleValue as PostgrestMap;
      }
      final result = await _resolver();
      return result as PostgrestMap;
    }, query: query);
  }

  @override
  PostgrestTransformBuilder<PostgrestMap?> maybeSingle() {
    query.maybeSingleCalled = true;
    return FakePostgrestTransformBuilder<PostgrestMap?>(() async {
      if (_hasSingleOverride) {
        return _singleValue as PostgrestMap?;
      }
      final result = await _resolver();
      if (result is List) {
        return result.isEmpty ? null : result.first as PostgrestMap;
      }
      return result as PostgrestMap?;
    }, query: query);
  }

  @override
  Stream<T> asStream() => _resolver().asStream();

  @override
  Future<T> catchError(Function onError, {bool Function(Object error)? test}) {
    return _resolver().catchError(onError, test: test);
  }

  @override
  Future<R> then<R>(
    FutureOr<R> Function(T value) onValue, {
    Function? onError,
  }) {
    return _resolver().then(onValue, onError: onError);
  }

  @override
  Future<T> timeout(Duration timeLimit, {FutureOr<T> Function()? onTimeout}) {
    return _resolver().timeout(timeLimit, onTimeout: onTimeout);
  }

  @override
  Future<T> whenComplete(FutureOr<void> Function() action) {
    return _resolver().whenComplete(action);
  }
}

class FakePostgrestFilterBuilder<T> extends FakePostgrestTransformBuilder<T>
    implements PostgrestFilterBuilder<T> {
  FakePostgrestFilterBuilder(
    super.resolver, {
    super.query,
    super.singleValue,
    super.hasSingleOverride,
  });

  @override
  PostgrestFilterBuilder<T> eq(String column, Object value) {
    query.filters.add('eq:$column=$value');
    return this;
  }

  @override
  PostgrestFilterBuilder<T> gte(String column, Object value) {
    query.filters.add('gte:$column=$value');
    return this;
  }

  @override
  PostgrestFilterBuilder<T> lte(String column, Object value) {
    query.filters.add('lte:$column=$value');
    return this;
  }

  @override
  PostgrestFilterBuilder<T> or(String filters, {String? referencedTable}) {
    query.filters.add('or:$filters');
    return this;
  }

  @override
  PostgrestFilterBuilder<T> inFilter(String column, List<Object?> values) {
    query.filters.add('in:$column=[${values.join(',')}]');
    return this;
  }
}

class FakeSupabaseStreamFilterBuilder extends Fake
    implements SupabaseStreamFilterBuilder {
  FakeSupabaseStreamFilterBuilder(this._stream, this.query);

  final Stream<List<Map<String, dynamic>>> _stream;
  final RecordedQuery query;

  @override
  SupabaseStreamBuilder eq(String column, Object value) {
    query.filters.add('eq:$column=$value');
    return this;
  }

  @override
  SupabaseStreamBuilder order(String column, {bool ascending = false}) {
    query.orders.add('$column:${ascending ? 'asc' : 'desc'}');
    return this;
  }

  @override
  SupabaseStreamBuilder limit(int count) {
    query.limitValue = count;
    return this;
  }

  @override
  StreamSubscription<List<Map<String, dynamic>>> listen(
    void Function(List<Map<String, dynamic>> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return _stream.listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  Stream<S> map<S>(S Function(List<Map<String, dynamic>> event) convert) {
    return _stream.map(convert);
  }

  @override
  Stream<List<Map<String, dynamic>>> where(
    bool Function(List<Map<String, dynamic>> event) test,
  ) {
    return _stream.where(test);
  }

  @override
  Stream<E> asyncMap<E>(
    FutureOr<E> Function(List<Map<String, dynamic>> event) convert,
  ) {
    return _stream.asyncMap(convert);
  }
}

// ignore: must_be_immutable — test fake sengaja mutable agar skenario bisa diubah per test.
class FakeSupabaseQueryBuilder extends Fake implements SupabaseQueryBuilder {
  FakeSupabaseQueryBuilder({
    this.selectResult = const [],
    this.queuedSelectResults,
    this.singleResult,
    this.hasSingleResult = false,
    this.maybeSingleResult,
    this.hasMaybeSingleResult = false,
    this.selectError,
    this.insertError,
    this.upsertError,
    this.updateError,
    this.deleteError,
    Stream<List<Map<String, dynamic>>>? streamEvents,
  }) : _streamEvents = streamEvents;

  PostgrestList selectResult;
  List<PostgrestList>? queuedSelectResults;
  Object? selectError;
  PostgrestMap? singleResult;
  bool hasSingleResult;
  PostgrestMap? maybeSingleResult;
  bool hasMaybeSingleResult;
  Object? insertError;
  Object? upsertError;
  Object? updateError;
  Object? deleteError;
  Stream<List<Map<String, dynamic>>>? _streamEvents;

  final List<RecordedQuery> queries = [];
  final List<Object> insertedPayloads = [];
  final List<Object> upsertedPayloads = [];
  final List<Map<dynamic, dynamic>> updatedPayloads = [];
  int deleteCount = 0;

  set streamEvents(Stream<List<Map<String, dynamic>>> value) =>
      _streamEvents = value;

  @override
  PostgrestFilterBuilder<PostgrestList> select([String columns = '*']) {
    final query = RecordedQuery('select', columns: columns);
    queries.add(query);

    final useSingleOverride = hasSingleResult || hasMaybeSingleResult;
    final singleValue = hasSingleResult ? singleResult : maybeSingleResult;
    final queued = queuedSelectResults;
    final response = (queued != null && queued.isNotEmpty)
        ? queued.removeAt(0)
        : selectResult;

    return FakePostgrestFilterBuilder<PostgrestList>(
      () async {
        if (selectError != null) throw selectError!;
        return response;
      },
      query: query,
      singleValue: singleValue,
      hasSingleOverride: useSingleOverride,
    );
  }

  @override
  PostgrestFilterBuilder<dynamic> insert(
    Object values, {
    bool defaultToNull = true,
  }) {
    final query = RecordedQuery('insert');
    queries.add(query);
    insertedPayloads.add(values);
    return FakePostgrestFilterBuilder<dynamic>(() async {
      if (insertError != null) throw insertError!;
      return values;
    }, query: query);
  }

  @override
  PostgrestFilterBuilder<dynamic> upsert(
    Object values, {
    String? onConflict,
    bool ignoreDuplicates = false,
    bool defaultToNull = true,
  }) {
    final query = RecordedQuery('upsert');
    queries.add(query);
    upsertedPayloads.add(values);
    return FakePostgrestFilterBuilder<dynamic>(() async {
      if (upsertError != null) throw upsertError!;
      return values;
    }, query: query);
  }

  @override
  PostgrestFilterBuilder<dynamic> update(Map<dynamic, dynamic> values) {
    final query = RecordedQuery('update');
    queries.add(query);
    updatedPayloads.add(values);
    return FakePostgrestFilterBuilder<dynamic>(() async {
      if (updateError != null) throw updateError!;
      return values;
    }, query: query);
  }

  @override
  PostgrestFilterBuilder<dynamic> delete() {
    final query = RecordedQuery('delete');
    queries.add(query);
    deleteCount++;
    return FakePostgrestFilterBuilder<dynamic>(() async {
      if (deleteError != null) throw deleteError!;
      return null;
    }, query: query);
  }

  @override
  SupabaseStreamFilterBuilder stream({required List<String> primaryKey}) {
    final query = RecordedQuery('stream', columns: primaryKey.join(','));
    queries.add(query);
    return FakeSupabaseStreamFilterBuilder(
      _streamEvents ?? const Stream.empty(),
      query,
    );
  }
}

/// Test harness terpusat untuk repository berbasis `SupabaseClient`.
class SupabaseTestHarness {
  static bool _fallbacksRegistered = false;

  SupabaseTestHarness() {
    if (!_fallbacksRegistered) {
      registerFallbackValue(const RealtimeChannelConfig());
      registerFallbackValue(FakeRealtimeChannel());
      _fallbacksRegistered = true;
    }
    when(() => client.auth).thenReturn(auth);
    when(
      () => client.channel(any(), opts: any(named: 'opts')),
    ).thenAnswer((_) => channel);
    when(() => client.removeChannel(any())).thenAnswer((_) async => 'ok');
  }

  final MockSupabaseClient client = MockSupabaseClient();
  final MockGoTrueClient auth = MockGoTrueClient();
  final MockUser user = MockUser();
  final FakeRealtimeChannel channel = FakeRealtimeChannel();

  void setAuthenticated(String userId) {
    when(() => user.id).thenReturn(userId);
    when(() => auth.currentUser).thenReturn(user);
  }

  void setUnauthenticated() {
    when(() => auth.currentUser).thenReturn(null);
  }

  void stubTable(String table, FakeSupabaseQueryBuilder builder) {
    when(() => client.from(table)).thenAnswer((_) => builder);
  }

  void stubRpc(
    String fn,
    Future<dynamic> Function(Map<String, dynamic>? params) handler,
  ) {
    when(
      () => client.rpc<dynamic>(
        fn,
        params: any(named: 'params'),
        get: any(named: 'get'),
      ),
    ).thenAnswer((invocation) {
      final params =
          invocation.namedArguments[#params] as Map<String, dynamic>?;
      return FakePostgrestFilterBuilder<dynamic>(() => handler(params));
    });
  }
}
