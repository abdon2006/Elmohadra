import 'package:elmohadra/features/home/domain/entities/batch_entry_entity.dart';
import 'package:elmohadra/features/home/domain/entities/home_last_file_entity.dart';
import 'package:elmohadra/features/home/domain/entities/home_user_entity.dart';
import 'package:equatable/equatable.dart';

/// كل حاجة الـ Home: اليوزر + رتبته في الدفعة + أوائل الدفعة + الملف الأخير.
class HomeDataEntity extends Equatable {
  final HomeUserEntity user;
  final BatchEntryEntity? ownRank;
  final List<BatchEntryEntity> leaderboard;
  final HomeLastFileEntity? lastFile;

  int get leaderboardTotal => leaderboard.length;

  List<BatchEntryEntity> get topThree => leaderboard.take(3).toList();

  const HomeDataEntity({
    required this.user,
    required this.leaderboard,
    this.ownRank,
    this.lastFile,
  });

  const HomeDataEntity.dummy({
    this.user = const HomeUserEntity.dummy(),
    this.ownRank,
    this.lastFile,
    this.leaderboard = const [],
  });

  @override
  List<Object?> get props => [user, ownRank, lastFile, leaderboard];
}
