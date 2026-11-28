import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/features/files/domain/entities/file_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

class FileCard extends StatelessWidget {
  final FileEntity file;
  final int index;
  final VoidCallback onTap;

  const FileCard({
    super.key,
    required this.file,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final isDone = file.isCompleted;

    return Material(
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.accent.withValues(alpha: 0.1),
        child: Ink(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md.w,
            vertical: AppSpacing.sm.h,
          ),
          decoration: BoxDecoration(
            color: theme.surface,
            borderRadius: BorderRadius.circular(AppRadius.md.r),
            border: Border.all(
              color: theme.onSurface.withValues(alpha: 0.15),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              _FileNumber(index: index, isDone: isDone),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'content.files.label'.tr(namedArgs: {'number': '$index'}),
                      style: AppTypography.bodySmall(
                        context,
                      ).copyWith(color: theme.onSurface.withValues(alpha: 0.6)),
                    ),
                    Text(
                      file.title,
                      style: AppTypography.cardTitle(context),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: AppSpacing.xs.h),
                    Row(
                      children: [
                        HugeIcon(
                          icon: isDone
                              ? HugeIcons.strokeRoundedCheckmarkCircle02
                              : HugeIcons.strokeRoundedSwords,
                          size: 14.sp,
                          color: isDone
                              ? AppColors.success
                              : theme.onSurface.withValues(alpha: 0.6),
                        ),
                        SizedBox(width: AppSpacing.xs.w),
                        Text(
                          isDone
                              ? 'content.files.done'.tr()
                              : 'content.files.not_started'.tr(),
                          style: AppTypography.muted(context).copyWith(
                            color: isDone
                                ? AppColors.success
                                : theme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              HugeIcon(
                icon: HugeIcons.strokeRoundedArrowLeft01,
                size: 20.sp,
                color: theme.onSurface.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FileNumber extends StatelessWidget {
  final int index;
  final bool isDone;

  const _FileNumber({required this.index, required this.isDone});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    return Container(
      height: 36.w,
      width: 36.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDone
            ? AppColors.success.withValues(alpha: 0.15)
            : theme.onSurface.withValues(alpha: 0.06),
      ),
      child: Center(
        child: Text(
          '$index',
          style: AppTypography.gameLabel(context).copyWith(
            fontSize: 14.sp,
            color: isDone ? AppColors.success : theme.onSurface,
          ),
        ),
      ),
    );
  }
}
