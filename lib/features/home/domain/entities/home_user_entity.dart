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
    this.level = 0,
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

  /// الـ XP المطلوب توصل للمستوى الجاي (`100 × L` لكل ليفل، نفس منحنى السيرفر).
  int get xpTarget => 50 * (level + 1) * level;

  /// تقدّم المستوى الحالي من 0 لـ 1.
  double get xpProgress {
    if (xpTarget <= 0) return 0;
    return (xp / xpTarget).clamp(0.0, 1.0);
  }

  /// الـ XP الباقي للمستوى الجاي.
  int get xpRemaining {
    final remaining = xpTarget - xp;
    if (remaining < 0) return 0;
    if (remaining > xpTarget) return xpTarget;
    return remaining;
  }

  /// نسبة الفوز = الفوز / إجمالي المعارك (0 لو مفيش معارك).
  int get winRatePercent =>
      totalBattles > 0 ? wonBattles * 100 ~/ totalBattles : 0;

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
