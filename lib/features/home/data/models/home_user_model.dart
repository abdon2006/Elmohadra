import 'package:elmohadra/features/home/domain/entities/home_user_entity.dart';

class HomeUserModel extends HomeUserEntity {
  const HomeUserModel({
    required super.id,
    required super.name,
    required super.nickname,
    required super.avatarImageUrl,
    required super.level,
    required super.xp,
    required super.coins,
    required super.totalBattles,
    required super.wonBattles,
    required super.defeatBattles,
    required super.drawBattles,
    required super.rankKey,
    required super.collegeId,
    required super.collegeName,
    required super.academicYear,
    super.lastFileId,
  });

  factory HomeUserModel.fromJson(Map<String, dynamic> json) {
    return HomeUserModel(
      id: json['id'] as String,
      name: (json['name'] ?? '') as String,
      nickname: (json['nickname'] ?? '') as String,
      avatarImageUrl: (json['avatar_image_url'] ?? '') as String,
      level: (json['level'] as int?) ?? 0,
      xp: (json['xp'] as int?) ?? 0,
      coins: (json['coins'] as int?) ?? 0,
      totalBattles: (json['total_battles'] as int?) ?? 0,
      wonBattles: (json['won_battles'] as int?) ?? 0,
      defeatBattles: (json['defeat_battles'] as int?) ?? 0,
      drawBattles: (json['draw_battles'] as int?) ?? 0,
      rankKey: (json['rank_key'] ?? '') as String,
      collegeId: (json['college_id'] ?? '') as String,
      collegeName: (json['college_name'] ?? '') as String,
      academicYear: (json['academic_year'] as int?) ?? 0,
      lastFileId: json['last_file_id'] as String?,
    );
  }
}
