import 'dart:async';

import 'package:elmohadra/core/constants/app_assets.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_duration.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class EventCarousel extends StatefulWidget {
  final VoidCallback? onTap;

  const EventCarousel({super.key, this.onTap});

  @override
  State<EventCarousel> createState() => _EventCarouselState();
}

class _EventCarouselState extends State<EventCarousel> {
  late final PageController _controller;
  List<String> eventImages = [
    AppAssets.boosEvent,
    AppAssets.pvpEvent,
    AppAssets.storeEvent,
    AppAssets.aiEvent,
    AppAssets.launchEvent,
  ];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.85);
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      final page = _controller.page?.round() ?? 0;
      final nextPage = (page + 1) % eventImages.length;
      _controller.animateToPage(
        duration: AppDuration.soSlow,
        curve: Curves.easeInOut,
        nextPage,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark
        ? AppColors.darkTextMuted.withValues(alpha: 0.3)
        : AppColors.lightTextMuted.withValues(alpha: 0.3);
    return SizedBox(
      height: 160.h,
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: eventImages.length,
              itemBuilder: (_, i) {
                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    double page = _controller.hasClients
                        ? (_controller.page ??
                              _controller.initialPage.toDouble())
                        : _controller.initialPage.toDouble();
                    final distance = (page - i).abs().clamp(0.0, 1.0);
                    final scale = 1 - (distance * 0.10);
                    final opacity = 1 - (distance * 0.45);
                    return Transform.scale(
                      scale: scale,
                      child: Opacity(opacity: opacity, child: child),
                    );
                  },
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onTap,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.md.r),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.md.r),

                        child: Image.asset(
                          eventImages[i],
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: AppSpacing.md.h),
          SmoothPageIndicator(
            effect: ExpandingDotsEffect(
              activeDotColor: AppColors.accent,
              dotHeight: AppSpacing.sm.w,
              dotWidth: AppSpacing.sm.w,
              strokeWidth: AppSpacing.md.w,
              dotColor: muted,
            ),
            controller: _controller,
            count: eventImages.length,
          ),
        ],
      ),
    );
  }
}
