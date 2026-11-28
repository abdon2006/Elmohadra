import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/constants/app_assets.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/features/chapters/domain/entities/chapter_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

class ChapterCard extends StatelessWidget {
  final ChapterEntity chapter;
  final void Function() onTap;
  final int index;

  const ChapterCard({
    super.key,
    required this.chapter,
    required this.onTap,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFinal = chapter.isFinal;
    final theme = Theme.of(context).colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark
        ? AppColors.darkTextMuted
        : AppColors.lightTextMuted.withValues(alpha: 0.2);
    return Material(
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      child: InkWell(
        splashColor: AppColors.accent.withValues(alpha: 0.1),
        onTap: onTap,
        child: Ink(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
          decoration: BoxDecoration(
            border: isFinal
                ? Border.all(color: AppColors.accent, width: 2.5)
                : Border.all(
                    color: theme.onSurface.withValues(alpha: 0.15),
                    width: 1.5,
                  ),
            color: theme.surface,
            borderRadius: BorderRadius.circular(AppRadius.md.r),
          ),
          child: Row(
            children: [
              if (!isFinal) _cardArrow(theme: theme),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isFinal)
                      Text(
                        'content.chapters.final'.tr(),
                        style: AppTypography.screenTitle(context)
                            .copyWith(color: AppColors.accent),
                      ),
                    if (!isFinal)
                      Text(
                        'content.chapters.label'.tr(
                          namedArgs: {'number': '$index'},
                        ),
                        style: AppTypography.bodySmall(context),
                      ),
                    Text(
                      chapter.title,
                      style: AppTypography.sectionTitle(context),
                    ),
                    SizedBox(height: AppSpacing.xs.h),
                    if (!isFinal)
                      _chapterDetails(context: context, chapter: chapter),

                    SizedBox(height: AppSpacing.xs.h),
                    if (!isFinal)
                      LinearProgressIndicator(
                        borderRadius: BorderRadius.circular(AppRadius.md.r),
                        backgroundColor: muted,
                        color: AppColors.accent,
                        value: chapter.fileProgress,
                      ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              SizedBox(
                height: 100.h,
                width: 100.w,
                child: Image.asset(
                  isFinal
                      ? AppAssets.finalChapterCard
                      : AppAssets.normalChapterCard,
                  alignment: Alignment.bottomLeft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _cardArrow({required ColorScheme theme}) {
  return Container(
    padding: EdgeInsets.all(AppSpacing.xs.sp),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: theme.onSurface.withValues(alpha: 0.05),
    ),
    child: Center(
      child: HugeIcon(
        icon: HugeIcons.strokeRoundedArrowRight01,
        color: theme.onSurface,
        size: 24.sp,
      ),
    ),
  );
}

Widget _chapterDetails({
  required BuildContext context,
  required ChapterEntity chapter,
}) {
  final theme = Theme.of(context).colorScheme;
  return Row(
    children: [
      HugeIcon(
        icon: HugeIcons.strokeRoundedSwords,
        size: 14.sp,
        color: theme.onSurface,
      ),
      SizedBox(width: AppSpacing.xs.w),
      Text(
        'content.chapters.battles'.tr(
          namedArgs: {
            'completed': '${chapter.completedFiles}',
            'total': '${chapter.filesCount}',
          },
        ),
        style: AppTypography.muted(context),
      ),
    ],
  );
}
