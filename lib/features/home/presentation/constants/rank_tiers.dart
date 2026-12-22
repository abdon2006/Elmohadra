import 'package:elmohadra/core/constants/app_assets.dart';
import 'package:flutter/material.dart';

/// رانك واحد من رانات اللعبة الستة: مفتاحه (نفس `users.rank_key`)،
/// اسمه في الترجمة، بادجته، مدى الليفل، ولونه المميز.
class RankTier {
  final String key;
  final String nameKey;
  final String badgeAsset;
  final int minLevel;

  /// `null` لآخر رانك (مفتوح للسقف).
  final int? maxLevel;
  final Color color;

  const RankTier({
    required this.key,
    required this.nameKey,
    required this.badgeAsset,
    required this.minLevel,
    required this.maxLevel,
    required this.color,
  });

  /// مدى الليفل زي ما بيتعرض تحت كل رانك: `1–5` · `50+`.
  String get rangeLabel =>
      maxLevel == null ? '$minLevel+' : '$minLevel–$maxLevel';

  /// نفس تقسيم `rank_for_level` في السيرفر (0022).
  static const List<RankTier> all = [
    RankTier(
      key: 'beginner',
      nameKey: 'ranks.beginner',
      badgeAsset: AppAssets.rankBeginner,
      minLevel: 1,
      maxLevel: 5,
      color: Color(0xFFC77B3E),
    ),
    RankTier(
      key: 'trainee',
      nameKey: 'ranks.trainee',
      badgeAsset: AppAssets.rankTrainee,
      minLevel: 6,
      maxLevel: 10,
      color: Color(0xFF8FA6C0),
    ),
    RankTier(
      key: 'skilled',
      nameKey: 'ranks.skilled',
      badgeAsset: AppAssets.rankSkilled,
      minLevel: 11,
      maxLevel: 19,
      color: Color(0xFF17B8A6),
    ),
    RankTier(
      key: 'expert',
      nameKey: 'ranks.expert',
      badgeAsset: AppAssets.rankExpert,
      minLevel: 20,
      maxLevel: 34,
      color: Color(0xFF9B6DFF),
    ),
    RankTier(
      key: 'legend',
      nameKey: 'ranks.legend',
      badgeAsset: AppAssets.rankLegend,
      minLevel: 35,
      maxLevel: 49,
      color: Color(0xFFF0B100),
    ),
    RankTier(
      key: 'conqueror',
      nameKey: 'ranks.conqueror',
      badgeAsset: AppAssets.rankConqueror,
      minLevel: 50,
      maxLevel: null,
      color: Color(0xFFFF3B3B),
    ),
  ];

  /// ترتيب الرانك الحالي في السلّم. `rank_key` من السيرفر هو المصدر الأول،
  /// ولو فاضي/مش معروف بنستنتجه من الليفل.
  static int indexFor({required String rankKey, required int level}) {
    final byKey = all.indexWhere((tier) => tier.key == rankKey);
    if (byKey != -1) return byKey;
    for (int i = all.length - 1; i >= 0; i--) {
      if (level >= all[i].minLevel) return i;
    }
    return 0;
  }
}
