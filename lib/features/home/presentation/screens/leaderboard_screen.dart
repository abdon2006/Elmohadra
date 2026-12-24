import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/di/injection.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_animated_entry.dart';
import 'package:elmohadra/core/widgets/app_state_message.dart';
import 'package:elmohadra/features/auth/presentation/blocs/Auth%20Bloc/bloc/auth_bloc.dart';
import 'package:elmohadra/features/auth/presentation/blocs/Auth%20Bloc/states/auth_states.dart';
import 'package:elmohadra/features/home/domain/entities/batch_entry_entity.dart';
import 'package:elmohadra/features/home/domain/entities/home_data_entity.dart';
import 'package:elmohadra/features/home/presentation/bloc/home_cache.dart';
import 'package:elmohadra/features/home/presentation/widgets/leaderboard/leadeboard_podium.dart';
import 'package:elmohadra/features/home/presentation/widgets/leaderboard/leaderboard_own_bar.dart';
import 'package:elmohadra/features/home/presentation/widgets/leaderboard/leaderboard_row.dart';
import 'package:elmohadra/features/home/presentation/widgets/leaderboard/leaderboard_sheets.dart';
import 'package:elmohadra/features/home/presentation/widgets/page_sub_screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  static const double _listTopExtent = 300;
  static const double _rowHeight = LeaderboardRow.height;
  static const double _ownBarSpace = 96;

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final homeData = _readCachedHome(context);
    final entries = homeData?.leaderboard ?? const <BatchEntryEntity>[];
    final userId = homeData?.user.id;
    final own = _resolveOwn(entries, homeData?.ownRank, userId);
    final gapToAbove = _gapToAbove(entries, own);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding.w,
                  ),
                  child: PageSubScreenHeader(
                    title: "home.leaderboard.title".tr(),
                    headerTap: () => showRulesSheet(context),
                  ),
                ),
                Expanded(
                  child: entries.isEmpty
                      ? AppStateMessage(
                          icon: HugeIcons.strokeRoundedRanking,
                          title: 'home.leaderboard.empty_title'.tr(),
                          subtitle: 'home.leaderboard.empty_sub'.tr(),
                        )
                      : _buildList(context, entries, userId),
                ),
              ],
            ),
            if (own != null)
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  minimum: EdgeInsets.only(bottom: 10.h),
                  child: LeaderboardOwnBar(
                    own: own,
                    gapToAbove: gapToAbove,
                    onTap: () => _scrollToOwn(own),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<BatchEntryEntity> entries,
    String? userId,
  ) {
    final topThree = entries.take(3).toList();
    final rest = entries.length > 3
        ? entries.skip(3).toList()
        : <BatchEntryEntity>[];

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPadding(
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSpacing.screenPadding.w,
            8.h,
            AppSpacing.screenPadding.w,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: LeaderBoardPodium(
              topThree: topThree,
              currentUserId: userId,
              onTap: (entry) =>
                  showStudentSheet(context, entry, isMe: entry.id == userId),
            ),
          ),
        ),
        if (rest.isNotEmpty) ...[
          SliverPadding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.screenPadding.w,
              18.h,
              AppSpacing.screenPadding.w,
              8.h,
            ),
            sliver: SliverToBoxAdapter(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'home.leaderboard.rest_title'.tr(),
                  style: AppTypography.sectionTitle(context)
                      .copyWith(fontSize: 20.sp),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding.w,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final entry = rest[index];
                return AppAnimatedEntry(
                  delay: Duration(milliseconds: (index * 100)),
                  child: LeaderboardRow(
                    entry: entry,
                    isMe: entry.id == userId,
                    isFirst: index == 0,
                    isLast: index == rest.length - 1,
                    onTap: () => showStudentSheet(
                      context,
                      entry,
                      isMe: entry.id == userId,
                    ),
                  ),
                );
              }, childCount: rest.length),
            ),
          ),
        ],
        SliverToBoxAdapter(child: SizedBox(height: _ownBarSpace.h + 40.h)),
      ],
    );
  }

  void _scrollToOwn(BatchEntryEntity own) {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final double target;

    if (own.rn <= 3) {
      target = 0;
    } else {
      final rowIndex = own.rn - 4;
      final raw = _listTopExtent.h + rowIndex * _rowHeight.h - 170.h;
      target = raw.clamp(0.0, position.maxScrollExtent).toDouble();
    }

    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }
}

HomeDataEntity? _readCachedHome(BuildContext context) {
  final auth = getIt<AuthBloc>().state;
  if (auth is! AuthAuthenticated) return null;
  return getIt<HomeCache>().read(auth.user.id);
}

BatchEntryEntity? _resolveOwn(
  List<BatchEntryEntity> entries,
  BatchEntryEntity? ownRank,
  String? userId,
) {
  if (ownRank != null) return ownRank;
  if (userId == null) return null;
  for (final entry in entries) {
    if (entry.id == userId) return entry;
  }
  return null;
}

int? _gapToAbove(List<BatchEntryEntity> entries, BatchEntryEntity? own) {
  if (own == null || own.rn <= 1) return null;
  for (final entry in entries) {
    if (entry.rn == own.rn - 1) {
      final gap = entry.xp - own.xp;
      return gap < 0 ? 0 : gap;
    }
  }
  return null;
}
