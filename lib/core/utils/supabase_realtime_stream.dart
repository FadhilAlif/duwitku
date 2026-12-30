import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Definisi langganan perubahan tabel PostgreSQL via Supabase Realtime.
class RealtimeTableSubscription {
  const RealtimeTableSubscription({
    required this.table,
    this.schema = 'public',
    this.filter,
  });

  final String table;
  final String schema;
  final PostgresChangeFilter? filter;
}

/// Membuat stream reaktif yang:
/// 1. Melakukan fetch awal segera via query server-side (mendukung OR, JOIN,
///    date range, dan filter kompleks yang tidak didukung `.stream()`).
/// 2. Berlangganan Supabase Realtime `postgres_changes` tanpa polling berkala.
/// 3. Menerapkan debounce & anti-overlap re-fetch agar tidak membanjiri server.
/// 4. Membersihkan timer serta channel Realtime saat stream dibatalkan.
Stream<T> createRealtimeQueryStream<T>({
  required SupabaseClient client,
  required String channelName,
  required List<RealtimeTableSubscription> subscriptions,
  required Future<T> Function() fetcher,
  Duration debounce = const Duration(milliseconds: 150),
}) {
  // ignore: close_sinks — cleanup dilakukan di onCancel; close() di dalam onCancel dapat deadlock.
  late final StreamController<T> controller;
  RealtimeChannel? channel;
  Timer? debounceTimer;
  var isCancelled = false;
  var isFetching = false;
  var needsRefetch = false;

  Future<void> runFetch() async {
    if (isCancelled) return;
    if (isFetching) {
      needsRefetch = true;
      return;
    }

    isFetching = true;
    try {
      final result = await fetcher();
      if (!isCancelled && !controller.isClosed) {
        controller.add(result);
      }
    } catch (error, stackTrace) {
      if (!isCancelled && !controller.isClosed) {
        controller.addError(error, stackTrace);
      }
    } finally {
      isFetching = false;
      if (needsRefetch && !isCancelled) {
        needsRefetch = false;
        unawaited(runFetch());
      }
    }
  }

  void scheduleRefetch() {
    if (isCancelled) return;
    debounceTimer?.cancel();
    debounceTimer = Timer(debounce, () {
      unawaited(runFetch());
    });
  }

  controller = StreamController<T>(
    onListen: () {
      unawaited(runFetch());

      final uniqueChannelName =
          '${channelName}_${DateTime.now().microsecondsSinceEpoch}';
      final createdChannel = client.channel(uniqueChannelName);

      for (final sub in subscriptions) {
        createdChannel.onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: sub.schema,
          table: sub.table,
          filter: sub.filter,
          callback: (_) => scheduleRefetch(),
        );

        // Event DELETE tidak mendukung filter kolom (payload hanya berisi PK),
        // sehingga langganan ber-filter tidak pernah menerimanya. Dengarkan DELETE
        // tanpa filter agar penghapusan tetap memicu refetch; hasilnya tetap
        // aman karena fetcher memakai query server-side + RLS.
        if (sub.filter != null) {
          createdChannel.onPostgresChanges(
            event: PostgresChangeEvent.delete,
            schema: sub.schema,
            table: sub.table,
            callback: (_) => scheduleRefetch(),
          );
        }
      }

      createdChannel.subscribe();
      channel = createdChannel;
    },
    onCancel: () async {
      isCancelled = true;
      debounceTimer?.cancel();
      debounceTimer = null;

      final activeChannel = channel;
      channel = null;
      if (activeChannel != null) {
        await client.removeChannel(activeChannel);
      }
    },
  );

  return controller.stream;
}
