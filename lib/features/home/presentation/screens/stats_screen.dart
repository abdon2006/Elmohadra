import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/di/injection.dart';
import 'package:elmohadra/core/routing/app_routes.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_animated_entry.dart';
import 'package:elmohadra/core/widgets/app_state_message.dart';
import 'package:elmohadra/features/auth/presentation/blocs/Auth%20Bloc/bloc/auth_bloc.dart';
import 'package:elmohadra/features/auth/presentation/blocs/Auth%20Bloc/states/auth_states.dart';
import 'package:elmohadra/features/home/domain/entities/home_data_entity.dart';
import 'package:elmohadra/features/home/presentation/bloc/home_cache.dart';
import 'package:elmohadra/features/home/presentation/constants/rank_tiers.dart';
import 'package:elmohadra/features/home/presentation/widgets/stats/rank_ladder.dart';
import 'package:elmohadra/features/home/presentation/widgets/stats/stats_grid.dart';
import 'package:elmohadra/features/home/presentation/widgets/stats/stats_hero_card.dart';
import 'package:elmohadra/features/home/presentation/widgets/stats/stats_xp_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeData = _readCachedHome(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding.w,
              ),
              child: const _StatsHeader(),
            ),
            Expanded(
              child: homeData == null
                  ? const _NoDataState()
                  : _StatsContent(homeData: homeData),
            ),
          ],
        ),
      ),
    );
  }

  HomeDataEntity? _readCachedHome(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return null;
    return getIt<HomeCache>().read(authState.user.id);
  }
}

class _StatsHeader extends StatelessWidget {
  const _StatsHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.md.h),
      child: Row(
        children: [
          Material(
            color: theme.surface,
            shape: const CircleBorder(),
            elevation: 2,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.home);
                }
              },
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.sm.w + 2),
                child: HugeIcon(
                  icon: isRtl
                      ? HugeIcons.strokeRoundedArrowRight01
                      : HugeIcons.strokeRoundedArrowLeft01,
                  size: 22.sp,
                  color: theme.onSurface,
                ),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.sm.w + 2),
          Expanded(
            child: Text(
              'home.stats.title'.tr(),
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: AppTypography.screenTitle(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoDataState extends StatelessWidget {
  const _NoDataState();

  @override
  Widget build(BuildContext context) {
    return AppStateMessage(
      icon: HugeIcons.strokeRoundedChartIncrease,
      title: 'home.stats.no_data'.tr(),
      subtitle: 'home.stats.no_data_sub'.tr(),
    );
  }
}

class _StatsContent extends StatelessWidget {
  final HomeDataEntity homeData;

  const _StatsContent({required this.homeData});

  @override
  Widget build(BuildContext context) {
    final user = homeData.user;
    final rankIndex = RankTier.indexFor(
      rankKey: user.rankKey,
      level: user.level,
    );
    final rank = RankTier.all[rankIndex];

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: AppSpacing.screenPadding.w,
        right: AppSpacing.screenPadding.w,
        bottom: AppSpacing.xl.h + AppSpacing.md.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppAnimatedEntry(
            child: StatsHeroCard(user: user, rank: rank),
          ),
          SizedBox(height: AppSpacing.sm.h + 2),
          AppAnimatedEntry(
            delay: const Duration(milliseconds: 200),
            child: StatsXpCard(user: user),
          ),
          SizedBox(height: AppSpacing.lg.h),
          AppAnimatedEntry(
            delay: const Duration(milliseconds: 300),
            child: RankLadder(currentIndex: rankIndex),
          ),
          SizedBox(height: AppSpacing.lg.h),
          AppAnimatedEntry(
            delay: const Duration(milliseconds: 400),
            child: StatsGrid(
              user: user,
              batchRank: homeData.ownRank?.rn,
              batchTotal: homeData.batchTotal,
            ),
          ),
        ],
      ),
    );
  }
}
