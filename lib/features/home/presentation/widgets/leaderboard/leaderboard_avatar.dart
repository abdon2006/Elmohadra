import 'package:cached_network_image/cached_network_image.dart';
import 'package:elmohadra/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class LeaderboardAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final double size;
  final Color? ringColor;
  final double ringWidth;
  final Color? backgroundColor;

  const LeaderboardAvatar({
    super.key,
    required this.imageUrl,
    required this.name,
    required this.size,
    this.ringColor,
    this.ringWidth = 0,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim() ?? '';
    final fallback = _InitialAvatar(
      name: name,
      size: size,
      backgroundColor: backgroundColor,
    );

    final avatar = ClipOval(
      child: url.isEmpty
          ? fallback
          : CachedNetworkImage(
              imageUrl: url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 180),
              placeholder: (context, url) => fallback,
              errorWidget: (context, url, error) => fallback,
            ),
    );

    if (ringColor == null || ringWidth <= 0) return avatar;

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ringWidth),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ringColor!, width: ringWidth),
      ),
      child: avatar,
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  final String name;
  final double size;
  final Color? backgroundColor;

  const _InitialAvatar({
    required this.name,
    required this.size,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed.substring(0, 1);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor ?? AppColors.accent.withValues(alpha: 0.85),
      ),
      child: Text(
        initial.toUpperCase(),
        style: TextStyle(
          fontFamily: 'Bungee',
          fontSize: size * 0.4,
          height: 1,
          color: AppColors.onAccent,
        ),
      ),
    );
  }
}
