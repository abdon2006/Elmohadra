import 'package:easy_localization/easy_localization.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:elmohadra/core/theme/app_radius.dart';
import 'package:elmohadra/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';

class AppBottomNav extends StatelessWidget {
  final void Function(int) onTap;
  final int currentIndex;

  const AppBottomNav({
    super.key,
    required this.onTap,
    required this.currentIndex,
  });

  static const List<({String labelKey, List<List<dynamic>>? icon})> _items = [
    (labelKey: 'bottom_nav.home', icon: HugeIcons.strokeRoundedHome05),
    (labelKey: 'bottom_nav.subjects', icon: HugeIcons.strokeRoundedGitbook),
    (labelKey: '', icon: null),
    (labelKey: 'bottom_nav.vault', icon: HugeIcons.strokeRoundedAsteroid01),
    (labelKey: 'bottom_nav.profile', icon: HugeIcons.strokeRoundedUser02),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme
        .of(context)
        .colorScheme;
    final bottomInset = MediaQuery
        .paddingOf(context)
        .bottom;
    final barHeight = 70.h + bottomInset;
    final fabSize = 62.w;
    final ringSize = fabSize + 12.w;
    final rise = ringSize / 2;
    final centerDip = 10.h;

    return SizedBox(
      height: barHeight + rise,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: barHeight,
            child: CustomPaint(
              painter: _NotchPainter(
                glowColor: AppColors.accent,
                cornerRadius: AppRadius.lg.r,
                cornerDrop: 14.h,
                notchHalf: 92.w,
                notchDepth: 28.h,
              ),
              child: Padding(
                padding: EdgeInsets.only(top: 20.h, bottom: bottomInset),
                child: Row(
                  children: List.generate(_items.length, (i) {
                    final item = _items[i];
                    if (item.icon == null) {
                      return const Expanded(child: SizedBox());
                    }
                    final isSelected = currentIndex == i;
                    final color = isSelected
                        ? AppColors.accent
                        : scheme.onSurface.withValues(alpha: 0.5);
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => onTap(i),
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedScale(
                          scale: isSelected ? 1.08 : 1,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              HugeIcon(
                                icon: item.icon!,
                                color: color,
                                size: 24.sp,
                              ),
                              SizedBox(height: 2.h),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                style: AppTypography.bodyMedium(context)
                                    .copyWith(
                                  fontSize: 10.sp,
                                  height: 1.2,
                                  color: color,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                                child: Text(item.labelKey.tr()),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
          Positioned(
            top: centerDip,
            child: _CenterButton(size: fabSize, onTap: () => onTap(2)),
          ),
        ],
      ),
    );
  }
}

class _CenterButton extends StatelessWidget {
  final double size;
  final VoidCallback onTap;

  const _CenterButton({required this.size, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme
        .of(context)
        .colorScheme;
    return Container(
      width: size + 12.w,
      height: size + 12.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: scheme.surface,
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.45),
            blurRadius: 22,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Material(
        color: AppColors.accent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.onAccent.withValues(alpha: 0.3),
          highlightColor: AppColors.onAccent.withValues(alpha: 0.1),
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedAdventure,
                color: AppColors.onAccent,
                size: 28.sp,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotchPainter extends CustomPainter {
  final Color color;
  final Color glowColor;
  final double cornerRadius;
  final double cornerDrop;
  final double notchHalf;
  final double notchDepth;

  const _NotchPainter({
    required this.color,
    required this.glowColor,
    required this.cornerRadius,
    required this.cornerDrop,
    required this.notchHalf,
    required this.notchDepth,
  });

  Path _buildTopEdge(Size size) {
    final w = size.width;
    final cx = w / 2;
    final r = cornerRadius;
    final crestLeft = cx - notchHalf * 1.4;
    final crestRight = cx + notchHalf * 1.4;

    return Path()
      ..moveTo(0, cornerDrop + r)
    // left corner
      ..cubicTo(0, cornerDrop + r * 0.45, r * 0.45, cornerDrop, r, cornerDrop)
    // rise to the left crest
      ..cubicTo(
        r + (crestLeft - r) * 0.45,
        cornerDrop,
        crestLeft - (crestLeft - r) * 0.35,
        0,
        crestLeft,
        0,
      )
    // crest into the cradle
      ..lineTo(cx - notchHalf, 0)
    // left wall of the cradle
      ..cubicTo(cx - notchHalf * 0.42, 0, cx, notchDepth * 0.42, cx, notchDepth)
    // right wall of the cradle
      ..cubicTo(
        cx,
        notchDepth * 0.42,
        cx + notchHalf * 0.42,
        0,
        cx + notchHalf,
        0,
      )
      ..lineTo(crestRight, 0)
    // descend to the right corner
      ..cubicTo(
        crestRight + (w - r - crestRight) * 0.35,
        0,
        w - r - (w - r - crestRight) * 0.45,
        cornerDrop,
        w - r,
        cornerDrop,
      )..cubicTo(
        w - r * 0.45,
        cornerDrop,
        w,
        cornerDrop + r * 0.45,
        w,
        cornerDrop + r,
      );
  }

  Path _buildPath(Size size) {
    final w = size.width;
    final h = size.height;
    return Path.from(_buildTopEdge(size))
      ..lineTo(w, h)..lineTo(0, h)
      ..close();
  }

  Shader _edgeShader(Size size) {
    final w = size.width;
    return LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        glowColor.withValues(alpha: 0.0),
        glowColor.withValues(alpha: 0.0),
        glowColor.withValues(alpha: 0.15),
        glowColor.withValues(alpha: 0.6),
        glowColor.withValues(alpha: 1.0),
        glowColor.withValues(alpha: 0.6),
        glowColor.withValues(alpha: 0.15),
        glowColor.withValues(alpha: 0.0),
        glowColor.withValues(alpha: 0.0),
      ],
      stops: const [0.0, 0.18, 0.28, 0.38, 0.5, 0.62, 0.72, 0.82, 1.0],
    ).createShader(Rect.fromLTWH(0, 0, w, 1));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildPath(size);

    // Soft shadow under the bar
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
    canvas.drawPath(path.shift(const Offset(0, 8)), shadow);

    // Fill
    canvas.drawPath(path, Paint()
      ..color = color);

    // Top edge: the glow is strongest under the button and fades out
    // toward the corners, so the red reflection stays around the FAB only.
    final topEdge = _buildTopEdge(size);
    final shader = _edgeShader(size);
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..shader = shader
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawPath(topEdge, glow);

    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = shader;
    canvas.drawPath(topEdge, border);
  }

  @override
  bool shouldRepaint(covariant _NotchPainter oldDelegate) =>
      oldDelegate.color != color ||
          oldDelegate.glowColor != glowColor ||
          oldDelegate.cornerRadius != cornerRadius ||
          oldDelegate.cornerDrop != cornerDrop ||
          oldDelegate.notchHalf != notchHalf ||
          oldDelegate.notchDepth != notchDepth;
}
