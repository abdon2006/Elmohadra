import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/routing/app_routes.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/core/widgets/app_button.dart';
import 'package:elmohadra/features/home/domain/entities/home_last_file_entity.dart';
import 'package:elmohadra/features/home/presentation/widgets/ticket_shape_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ContinueCard extends StatelessWidget {
  final HomeLastFileEntity? lastFile;

  const ContinueCard({super.key, required this.lastFile});

  @override
  Widget build(BuildContext context) {
    final file = lastFile;

    return Material(
      elevation: 2,
      color: Theme.of(context).colorScheme.surface,
      shape: const TicketShapeBorder(),
      child: Stack(
        children: [
          if (file != null)
            Positioned(
              left: AppSpacing.xxl.w,
              top: AppSpacing.xl.h,
              child: _FloatingSwordIcon(),
            ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xl.w,
              vertical: AppSpacing.md.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (file != null)
                  Text(
                    'home.continue_title'.tr(),
                    style: AppTypography.sectionTitle(context),
                  ),
                SizedBox(height: AppSpacing.sm.h),

                if (file == null) ...[
                  Text(
                    'home.continue_empty'.tr(),
                    style: AppTypography.sectionTitle(context)
                        .copyWith(color: AppColors.accent),
                  ),
                  SizedBox(height: AppSpacing.md.h),
                ] else ...[
                  Text(
                    file.subjectTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.sectionTitle(context)
                        .copyWith(color: AppColors.accent),
                  ),
                  SizedBox(height: AppSpacing.md.h),
                ],
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    title: file == null
                        ? 'home.start_new_button'.tr()
                        : 'home.continue_button'.tr(),
                    onTap: () => file != null
                        ? context.go(
                            '/subjects/${file.subjectId}/chapters',
                            extra: file.subjectTitle,
                          )
                        : context.go(AppRoutes.subjects),
                    type: AppButtonType.primary,
                    isLoading: false,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingSwordIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Skeleton.ignore(
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.25),
              blurRadius: 16,
              spreadRadius: 2,
            ),
          ],
        ),
        alignment: Alignment.center,
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedSword01,
          size: 32.sp,
          color: AppColors.accent,
        ),
      ),
    );
  }
}
