import 'package:flutter/material.dart';

class PodiumAnimation extends StatefulWidget {
  final Widget child;
  final Duration delay;
  const PodiumAnimation({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  @override
  State<PodiumAnimation> createState() => _PodiumAnimationState();
}

class _PodiumAnimationState extends State<PodiumAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _scale = Tween<double>(
      begin: 0.88,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    Future.delayed(widget.delay, () => _controller.forward());
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
