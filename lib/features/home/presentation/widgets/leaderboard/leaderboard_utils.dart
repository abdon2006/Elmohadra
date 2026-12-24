import 'package:elmohadra/features/home/domain/entities/batch_entry_entity.dart';
import 'package:elmohadra/features/home/presentation/constants/rank_tiers.dart';
import 'package:flutter/material.dart';

const Color kGoldMedal = Colors.amber;
const Color kSilverMedal = Color(0xFFC3CBD6);
const Color kBronzeMedal = Color(0xFFD48A4C);

Color medalColorForRank(int rn) => switch (rn) {
  1 => kGoldMedal,
  2 => kSilverMedal,
  3 => kBronzeMedal,
  _ => const Color(0xFF1B3A6B),
};

RankTier tierForEntry(BatchEntryEntity entry) =>
    RankTier.all[RankTier.indexFor(rankKey: entry.rankKey, level: entry.level)];

String formatNumber(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
