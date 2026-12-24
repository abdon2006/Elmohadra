import 'package:elmohadra/features/home/domain/entities/batch_entry_entity.dart';

class BatchEntryModel extends BatchEntryEntity {
  const BatchEntryModel({
    required super.rn,
    required super.id,
    required super.name,
    required super.nickname,
    required super.xp,
    required super.level,
    required super.rankKey,
    required super.avatarUrl,
    required super.avatarKey,
  });

  factory BatchEntryModel.fromJson(Map<String, dynamic> json) {
    return BatchEntryModel(
      rn: (json['rn'] as int?) ?? 0,
      id: json['id'] as String,
      name: (json['name'] ?? '') as String,
      nickname: (json['nickname'] ?? '') as String,
      xp: (json['xp'] as int?) ?? 0,
      level: (json['level'] as int?) ?? 0,
      rankKey: (json['rank_key'] ?? '') as String,
      avatarUrl: json['avatar_url'] as String?,
      avatarKey: (json['avatar_key'] ?? '') as String,
    );
  }
}
