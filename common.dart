import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/sitter.dart';

/// Circular initials avatar with a soft gradient, used everywhere a
/// sitter or parent's photo would go until real photo uploads are wired up.
class InitialsAvatar extends StatelessWidget {
  final String name;
  final double size;
  final List<Color> gradient;

  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 56,
    this.gradient = const [AppColors.blush, AppColors.sage],
  });

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().isEmpty
        ? '?'
        : name.trim().split(' ').map((w) => w[0]).take(2).join();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      alignment: Alignment.center,
      child: Text(
        initials.toUpperCase(),
        style: AppTextStyles.display(size: size * 0.36, color: AppColors.white),
      ),
    );
  }
}

class CozyBadge extends StatelessWidget {
  final String label;
  final bool sageStyle;

  const CozyBadge({super.key, required this.label, this.sageStyle = true});

  @override
  Widget build(BuildContext context) {
    final bg = sageStyle ? AppColors.sageDeep.withOpacity(0.12) : AppColors.blushDeep.withOpacity(0.25);
    final fg = sageStyle ? AppColors.sageDeep : AppColors.errorRed;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: AppTextStyles.caption(size: 11.5, color: fg)),
    );
  }
}

/// Compact row card for a sitter, used on Home and Search screens.
class SitterRowCard extends StatelessWidget {
  final Sitter sitter;
  final VoidCallback onTap;

  const SitterRowCard({super.key, required this.sitter, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: AppColors.ink.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 3))],
        ),
        child: Row(
          children: [
            InitialsAvatar(name: sitter.name, gradient: const [AppColors.blush, AppColors.blushDeep]),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(sitter.name, style: AppTextStyles.display(size: 15.5), overflow: TextOverflow.ellipsis),
                      ),
                      Text('\$${sitter.rate.toStringAsFixed(0)}/hr',
                          style: AppTextStyles.body(size: 14, weight: FontWeight.w800, color: AppColors.sageDeep)),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 14, color: AppColors.blushDeep),
                      const SizedBox(width: 2),
                      Text('${sitter.rating} (${sitter.reviewCount})', style: AppTextStyles.caption()),
                      const SizedBox(width: 10),
                      const Icon(Icons.location_on_rounded, size: 13, color: AppColors.inkSoft),
                      const SizedBox(width: 2),
                      Text('${sitter.distanceMiles.toStringAsFixed(1)} mi', style: AppTextStyles.caption()),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
