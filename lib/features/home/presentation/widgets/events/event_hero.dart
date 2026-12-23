import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_shadows.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:elmohadra/features/home/domain/entities/event_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// كارت الهيرو = الفيتشر المميزة (الإيفنت الرئيسي) بصورة كاملة،
/// وتحت العنوان والوصف في آخر الكارت مع scrim غامق للقراءة.
class EventHero extends StatelessWidget {
  final EventEntity event;

  const EventHero({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md.r);

    return Container(
      height: 220.h,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.card,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(event.imageAsset, fit: BoxFit.cover),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.18, 0.6, 1.0],
                  colors: [
                    Colors.transparent,
                    AppColors.darkBgPrimary.withValues(alpha: 0.45),
                    AppColors.darkBgPrimary.withValues(alpha: 0.96),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              start: 16.w,
              end: 16.w,
              bottom: 14.h,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.titleKey,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.screenTitle(context).copyWith(
                      fontSize: 34.sp,
                      height: 1.15,
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  if (event.descriptionKey.isNotEmpty) ...[
                    SizedBox(height: AppSpacing.xs.h + 2),
                    Text(
                      event.descriptionKey,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall(context).copyWith(
                        fontSize: 12.5.sp,
                        height: 1.55,
                        color: AppColors.darkTextPrimary.withValues(
                          alpha: 0.86,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
