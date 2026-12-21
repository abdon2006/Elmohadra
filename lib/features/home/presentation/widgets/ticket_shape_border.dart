import 'package:flutter/material.dart';

class TicketShapeBorder extends ShapeBorder {
  final double radius;
  final double notchDepth;
  final double notchHeight;
  final double rightOffset;
  final double leftOffset;
  final double rightSlant;
  final double leftSlant;
  final double borderWidth;
  final Color glowColor;

  const TicketShapeBorder({
    this.radius = 16,
    this.notchDepth = 10,
    this.notchHeight = 14,
    this.rightOffset = 12,
    this.leftOffset = -12,
    this.rightSlant = 8,
    this.leftSlant = -8,
    this.borderWidth = 1.2,
    this.glowColor = const Color(0xFFFF3B3B),
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(borderWidth);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final rightMidY = rect.center.dy + rightOffset;
    final leftMidY = rect.center.dy + leftOffset;

    return Path()
      // الحافة العلوية
      ..moveTo(rect.left + radius, rect.top)
      ..lineTo(rect.right - radius, rect.top)
      ..arcToPoint(
        Offset(rect.right, rect.top + radius),
        radius: Radius.circular(radius),
      )
      // الجنب اليمين: دخول، طرف، خروج بميل مختلف
      ..lineTo(rect.right, rightMidY - notchHeight)
      ..lineTo(rect.right - notchDepth, rightMidY)
      ..lineTo(rect.right, rightMidY + notchHeight + rightSlant)
      ..lineTo(rect.right, rect.bottom - radius)
      ..arcToPoint(
        Offset(rect.right - radius, rect.bottom),
        radius: Radius.circular(radius),
      )
      // الحافة السفلية
      ..lineTo(rect.left + radius, rect.bottom)
      ..arcToPoint(
        Offset(rect.left, rect.bottom - radius),
        radius: Radius.circular(radius),
      )
      // الجنب الشمال: نفس الفكرة بميل معاكس
      ..lineTo(rect.left, leftMidY + notchHeight)
      ..lineTo(rect.left + notchDepth, leftMidY)
      ..lineTo(rect.left, leftMidY - notchHeight + leftSlant)
      ..lineTo(rect.left, rect.top + radius)
      ..arcToPoint(
        Offset(rect.left + radius, rect.top),
        radius: Radius.circular(radius),
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          glowColor,
          glowColor.withValues(alpha: 0.0),
          glowColor.withValues(alpha: 0.6),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(rect);

    canvas.drawPath(getOuterPath(rect, textDirection: textDirection), paint);
  }

  @override
  ShapeBorder scale(double t) => this;
}
