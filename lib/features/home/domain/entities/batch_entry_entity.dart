import 'package:equatable/equatable.dart';

/// صف واحد من نتيجة RPC `get_batch_leaderboard`:
/// ترتيب الدفعة (rn) + بيانات المستخدم.
class BatchEntryEntity extends Equatable {
  final int rn;
  final String id;
  final String name;
  final String nickname;
  final int xp;
  final int level;
  final String rankKey;
  final String? avatarUrl;
  final String avatarKey;

  const BatchEntryEntity({
    required this.rn,
    required this.id,
    required this.name,
    required this.nickname,
    required this.xp,
    required this.level,
    required this.rankKey,
    required this.avatarUrl,
    required this.avatarKey,
  });

  const BatchEntryEntity.dummy({
    this.rn = 1,
    this.id = '',
    this.name = '',
    this.nickname = '',
    this.xp = 0,
    this.level = 1,
    this.rankKey = '',
    this.avatarKey = '',
    this.avatarUrl = '',
  });

  @override
  List<Object?> get props => [
    rn,
    id,
    name,
    nickname,
    xp,
    level,
    rankKey,
    avatarKey,
    avatarUrl,
  ];
}
