import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';

class AppLoadingIndicator extends StatelessWidget {
  final Color? color;
  final double? size;
  final int? duration;

  const AppLoadingIndicator({super.key, this.color, this.size, this.duration});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size ?? 82.w,
      width: size ?? 82.w,
      child: Lottie.asset('assets/animations/morphing-shape.json'),
    );
  }
}
