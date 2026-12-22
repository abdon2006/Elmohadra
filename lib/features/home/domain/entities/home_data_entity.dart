import 'package:elmohadra/features/home/domain/entities/batch_entry_entity.dart';
import 'package:elmohadra/features/home/domain/entities/home_last_file_entity.dart';
import 'package:elmohadra/features/home/domain/entities/home_user_entity.dart';
import 'package:equatable/equatable.dart';

/// كل حاجة الـ Home: اليوزر + رتبته في الدفعة + أوائل الدفعة + الملف الأخير.
class HomeDataEntity extends Equatable {
  final HomeUserEntity user;
  final BatchEntryEntity? ownRank;
  final List<BatchEntryEntity> topThree;
  final HomeLastFileEntity? lastFile;

  /// إجمالي عدد طلاب الدفعة (نفس الكلية + السنة) — بييجي من طول نتيجة
  /// `get_batch_leaderboard` الحالية لحد ما الـ RPC يرجّع `total` مع pagination.
  final int batchTotal;

  const HomeDataEntity({
    required this.user,
    this.ownRank,
    this.topThree = const [],
    this.lastFile,
    this.batchTotal = 0,
  });

  const HomeDataEntity.dummy({
    this.user = const HomeUserEntity.dummy(),
    this.ownRank,
    this.topThree = const [],
    this.lastFile,
    this.batchTotal = 0,
  });

  @override
  List<Object?> get props => [user, ownRank, topThree, lastFile, batchTotal];
}
