import 'package:supabase_flutter/supabase_flutter.dart';

import 'outbox.dart';

/// Delivers outbox items to Supabase tables. `user_id` columns default to
/// auth.uid() in the database, so payloads never carry a user id.
class SupabaseRemoteSink implements RemoteSink {
  SupabaseRemoteSink(this._client);

  final SupabaseClient _client;

  @override
  bool get isConfigured => true;

  @override
  bool get isAvailable => _client.auth.currentUser != null;

  @override
  Future<void> send(OutboxItem item) async {
    final table = _client.from(item.table);
    switch (item.op) {
      case OutboxOp.insert:
        // client_id makes retries safe: if the app was killed after sending
        // but before clearing the item, the resend is ignored, not duplicated.
        await table.upsert(
          {...item.payload, 'client_id': item.id},
          onConflict: 'client_id',
          ignoreDuplicates: true,
        );
      case OutboxOp.upsert:
        await table.upsert({
          ...item.payload,
          'user_id': _client.auth.currentUser!.id,
        });
      case OutboxOp.delete:
        var query = table.delete();
        for (final entry in item.payload.entries) {
          query = query.eq(entry.key, entry.value as Object);
        }
        await query;
    }
  }
}
