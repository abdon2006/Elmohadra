import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/routing/app_routes.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class EventHeader extends StatelessWidget {
  const EventHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;
    final theme = Theme.of(context).colorScheme;

    final buttonPadding = AppSpacing.sm.w + 2;
    final buttonSize = 22.sp + buttonPadding * 2;

    return SizedBox(
      height: 44.w,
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
                padding: EdgeInsets.all(buttonPadding),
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
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'home.events.title'.tr(),
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: AppTypography.screenTitle(context)
                      .copyWith(fontSize: 30.sp, height: 1.2),
                ),
              ),
            ),
          ),
          // موازنة لعرض زر الرجوع عشان العنوان يفضل في نص الشاشة بالظبط.
          SizedBox(width: buttonSize),
        ],
      ),
    );
  }
}
