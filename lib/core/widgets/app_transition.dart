import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

CustomTransitionPage<T> buildPageTransition<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 340),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final progress = CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOutCubicEmphasized,
        reverseCurve: Curves.easeInOutCubic,
      );

      return AnimatedBuilder(
        animation: progress,
        builder: (context, child) {
          final t = progress.value;
          return ClipPath(
            clipper: _DiagonalWipeClipper(progress: t),
            child: Stack(
              fit: StackFit.expand,
              children: [
                child!,
                if (t > 0.02 && t < 0.98)
                  IgnorePointer(
                    child: CustomPaint(
                      painter: _WipeEdgeGlowPainter(progress: t),
                    ),
                  ),
              ],
            ),
          );
        },
        child: child,
      );
    },
  );
}

class _DiagonalWipeClipper extends CustomClipper<Path> {
  final double progress;

  _DiagonalWipeClipper({required this.progress});

  @override
  Path getClip(Size size) {
    final path = Path();
    // زاوية مسح قطرية تتسع من الركن العلوي الأيسر لحد تغطية الشاشة بالكامل
    final sweep = size.width + size.height;
    final current = sweep * progress;

    path.moveTo(0, 0);
    path.lineTo(current.clamp(0, size.width * 1.4), 0);
    path.lineTo(0, current.clamp(0, size.height * 1.4));
    path.close();

    // تغطية كاملة بمجرد الاقتراب من النهاية لتفادي أي فراغ في الزوايا
    if (progress >= 0.92) {
      return Path()..addRect(Offset.zero & size);
    }

    final expanded = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, (current - size.width).clamp(0, size.height))
      ..lineTo((current - size.height).clamp(0, size.width), size.height)
      ..lineTo(0, size.height)
      ..close();

    return Path.combine(PathOperation.union, path, expanded);
  }

  @override
  bool shouldReclip(covariant _DiagonalWipeClipper oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _WipeEdgeGlowPainter extends CustomPainter {
  final double progress;

  _WipeEdgeGlowPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final sweep = size.width + size.height;
    final d = sweep * progress;

    final start = Offset(d.clamp(0, size.width), 0);
    final end = Offset(0, d.clamp(0, size.height));

    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.55),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromPoints(start, end))
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    canvas.drawLine(start, end, paint);
  }

  @override
  bool shouldRepaint(covariant _WipeEdgeGlowPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
