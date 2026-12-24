import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/routing/app_routes.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/widgets/app_Section_title.dart';
import 'package:elmohadra/core/widgets/app_divider.dart';
import 'package:elmohadra/features/home/domain/entities/home_data_entity.dart';
import 'package:elmohadra/features/home/presentation/widgets/continue_card.dart';
import 'package:elmohadra/features/home/presentation/widgets/event_carousel.dart';
import 'package:elmohadra/features/home/presentation/widgets/home_header.dart';
import 'package:elmohadra/features/home/presentation/widgets/level_card.dart';
import 'package:elmohadra/features/home/presentation/widgets/stat_row.dart';
import 'package:elmohadra/features/home/presentation/widgets/top_three_block.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class HomeContent extends StatelessWidget {
  final HomeDataEntity homeData;
  final VoidCallback onNotificationTap;

  const HomeContent({
    super.key,
    required this.homeData,
    required this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final user = homeData.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding.w,
            ),
            child: HomeHeader(user: user, onNotificationTap: onNotificationTap),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding.w,
            ),
            child: appDivider(isDark: isDark),
          ),
          SizedBox(height: AppSpacing.sm.h),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding.w,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSectionTitle(
                  onTapTitle: 'المزيد',
                  title: 'احصائياتك',
                  onTap: () => context.push(AppRoutes.stats),
                ),
                LevelCard(
                  user: user,
                  onTap: () => context.push(AppRoutes.stats),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.sm.h),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding.w,
            ),
            child: StatRow(
              totalBattles: user.totalBattles,
              rankNumber: homeData.ownRank?.rn ?? 0,
              wonBattles: user.wonBattles,
              onTap: () => context.push(AppRoutes.stats),
            ),
          ),
          SizedBox(height: AppSpacing.md.h),

          Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding.w,
                ),
                child: AppSectionTitle(
                  onTapTitle: 'التفاصيل',
                  title: 'الأحداث والعروض',
                  onTap: () => context.push(AppRoutes.events),
                ),
              ),
              EventCarousel(onTap: () => context.push(AppRoutes.events)),
            ],
          ),
          SizedBox(height: AppSpacing.lg.h),

          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding.w,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSectionTitle(
                  onTapTitle: 'ترتيب الدفعة',
                  title: 'home.top3_title'.tr(),
                  onTap: () => context.push(AppRoutes.leaderBoard),
                ),
                TopThreeBlock(
                  topThree: homeData.topThree,
                  ownRank: homeData.ownRank,
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.lg.h),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding.w,
            ),
            child: ContinueCard(lastFile: homeData.lastFile),
          ),
        ],
      ),
    );
  }
}
