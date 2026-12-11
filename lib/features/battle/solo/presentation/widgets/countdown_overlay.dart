import 'dart:ui';

import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CountdownOverlay extends StatelessWidget {
  final String label;
  final String? subtitle;

  const CountdownOverlay({super.key, required this.label, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.45)),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: Text(
                  label,
                  key: ValueKey(label),
                  style: AppTypography.countdown(context)
                      .copyWith(fontSize: 120.sp, height: 1),
                ),
              ),
              SizedBox(height: AppSpacing.md.h),
              if (subtitle != null)
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall(context)
                      .copyWith(color: onSurface.withValues(alpha: 0.7)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
