import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'database_provider.dart';

/// Character of the day: the same for everyone on a given calendar day (local date),
/// picked from a pool of common characters that are built from parts.
final charOfDayProvider = FutureProvider<String?>((ref) async {
  final pool = await ref.read(databaseProvider).characterDao.getDailyPool();
  if (pool.isEmpty) return null;
  final now = DateTime.now();
  final day = DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/ 86400000;
  // Spread consecutive days across the pool (7919 is prime, so every character comes up).
  return pool[(day * 7919) % pool.length];
});
