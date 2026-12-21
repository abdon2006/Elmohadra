import 'package:equatable/equatable.dart';

class HomeUserEntity extends Equatable {
  final String id;
  final String name;
  final String nickname;
  final String avatarImageUrl;
  final int level;
  final int xp;
  final int coins;
  final int totalBattles;
  final int wonBattles;
  final int defeatBattles;
  final int drawBattles;
  final String rankKey;
  final String collegeId;
  final String collegeName;
  final int academicYear;
  final String? lastFileId;

  const HomeUserEntity({
    required this.id,
    required this.name,
    required this.nickname,
    required this.avatarImageUrl,
    required this.level,
    required this.xp,
    required this.coins,
    required this.totalBattles,
    required this.wonBattles,
    required this.defeatBattles,
    required this.drawBattles,
    required this.rankKey,
    required this.collegeId,
    required this.collegeName,
    required this.academicYear,
    this.lastFileId,
  });

  const HomeUserEntity.dummy({
    this.id = '',
    this.name = '',
    this.nickname = '',
    this.avatarImageUrl = '',
    this.level = 1,
    this.xp = 0,
    this.coins = 0,
    this.totalBattles = 1,
    this.wonBattles = 0,
    this.defeatBattles = 0,
    this.drawBattles = 0,
    this.rankKey = '',
    this.collegeId = '',
    this.collegeName = '',
    this.academicYear = 1,
  }) : lastFileId = null;

  @override
  List<Object?> get props => [
    id,
    name,
    nickname,
    avatarImageUrl,
    level,
    xp,
    coins,
    totalBattles,
    wonBattles,
    defeatBattles,
    drawBattles,
    rankKey,
    collegeId,
    collegeName,
    academicYear,
    lastFileId,
  ];
}
