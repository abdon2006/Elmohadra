import 'dart:ui' as ui;

import 'package:elmohadra/core/routing/app_routes.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

class PageSubScreenHeader extends StatelessWidget {
  final String title;
  final VoidCallback? headerTap;
  const PageSubScreenHeader({super.key, required this.title, this.headerTap});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;
    return Container(
      margin: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
      child: Row(
        children: [
          _CircleButton(
            icon: isRtl
                ? HugeIcons.strokeRoundedArrowRight01
                : HugeIcons.strokeRoundedArrowLeft01,
            onTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.home);
              }
            },
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: AppTypography.screenTitle(context),
                ),
              ),
            ),
          ),
          if (headerTap != null)
            _CircleButton(
              icon: HugeIcons.strokeRoundedInformationCircle,
              onTap: headerTap,
            ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final List<List<dynamic>> icon;
  final VoidCallback? onTap;

  const _CircleButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;

    return Material(
      color: theme.surface,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.sm.w + 2),
          child: HugeIcon(icon: icon, size: 22.sp, color: theme.onSurface),
        ),
      ),
    );
  }
}
