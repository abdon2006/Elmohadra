import 'package:elmohadra/core/theme/app_spacing.dart';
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
          SizedBox(height: AppSpacing.md.h),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding.w,
            ),
            child: LevelCard(user: user),
          ),
          SizedBox(height: AppSpacing.md.h),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding.w,
            ),
            child: StatRow(
              totalBattles: user.totalBattles,
              rankNumber: homeData.ownRank?.rn ?? 0,
              wonBattles: user.wonBattles,
            ),
          ),
          SizedBox(height: AppSpacing.md.h),
          EventCarousel(),
          SizedBox(height: AppSpacing.md.h),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding.w,
            ),
            child: ContinueCard(lastFile: homeData.lastFile),
          ),
          SizedBox(height: AppSpacing.md.h),

          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding.w,
            ),
            child: TopThreeBlock(topThree: homeData.topThree),
          ),
        ],
      ),
    );
  }
}
