import 'package:hive_flutter/hive_flutter.dart';

import '../domain/entities/match_record.dart';
import '../domain/repositories/history_repository.dart';

/// Implementación de [HistoryRepository] con Hive (local).
class HiveHistoryRepository implements HistoryRepository {
  HiveHistoryRepository({Box<List>? box})
      : _box = box ?? Hive.box<List>('matchHistory');

  final Box<List> _box;

  static const _key = 'records';

  @override 
  Future<List<MatchRecord>> getRecent({int limit = 50}) async {
    final raw = _box.get(_key) ?? const [];
    final list = raw.cast<Map>().map((e) {
      return MatchRecord.fromJson(Map<String, dynamic>.from(e));
    }).toList();
    list.sort((a, b) => b.playedAt.compareTo(a.playedAt));
    return list.take(limit).toList();
  }

  @override
  Future<void> add(MatchRecord record) async {
    final list = [...(_box.get(_key) ?? const []), record.toJson()];
    if (list.length > 100) list.removeRange(0, list.length - 100);
    await _box.put(_key, list);
  }
}