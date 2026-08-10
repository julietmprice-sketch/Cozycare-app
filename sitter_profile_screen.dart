import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/sitter.dart';
import '../../services/firestore_service.dart';
import '../../widgets/common.dart';
import 'booking_screen.dart';

class SitterProfileScreen extends StatefulWidget {
  final String sitterId;
  const SitterProfileScreen({super.key, required this.sitterId});

  @override
  State<SitterProfileScreen> createState() => _SitterProfileScreenState();
}

class _SitterProfileScreenState extends State<SitterProfileScreen> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Sitter?>(
      future: FirestoreService().getSitter(widget.sitterId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.sageDeep)));
        }
        final sitter = snapshot.data;
        if (sitter == null) {
          return const Scaffold(body: Center(child: Text('Sitter not found.')));
        }

        return Scaffold(
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Container(
                      height: 220,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [AppColors.blush, AppColors.blushDeep], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                      ),
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _circleIconButton(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
                              _circleIconButton(
                                _saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                () => setState(() => _saved = !_saved),
                                color: _saved ? AppColors.errorRed : AppColors.ink,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Transform.translate(
                            offset: const Offset(0, -36),
                            child: Container(
                              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.cream, width: 4)),
                              child: InitialsAvatar(name: sitter.name, size: 72, gradient: const [AppColors.blush, AppColors.blushDeep]),
                            ),
                          ),
                          Transform.translate(
                            offset: const Offset(0, -20),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(sitter.name, style: AppTextStyles.display(size: 22)),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${sitter.rating} · ${sitter.reviewCount} reviews · ${sitter.experienceLabel}',
                                        style: AppTextStyles.caption(size: 13),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('\$${sitter.rate.toStringAsFixed(0)}', style: AppTextStyles.display(size: 20, color: AppColors.sageDeep)),
                                    Text('per hour', style: AppTextStyles.caption(size: 11)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (sitter.backgroundChecked) const CozyBadge(label: 'Background Checked'),
                              if (sitter.cprCertified) const CozyBadge(label: 'CPR Certified', sageStyle: false),
                              ...sitter.tags.map((t) => CozyBadge(label: t)),
                            ],
                          ),
                          const SizedBox(height: 22),
                          Text('About', style: AppTextStyles.display(size: 16)),
                          const SizedBox(height: 8),
                          Text(sitter.about, style: AppTextStyles.body(size: 14, weight: FontWeight.w500, color: const Color(0xFF5C5A57))),
                          const SizedBox(height: 22),
                          Text('Languages', style: AppTextStyles.display(size: 16)),
                          const SizedBox(height: 8),
                          Text(sitter.languages, style: AppTextStyles.body(size: 14, weight: FontWeight.w500, color: const Color(0xFF5C5A57))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  decoration: BoxDecoration(color: AppColors.cream, border: Border(top: BorderSide(color: AppColors.ink.withOpacity(0.06)))),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.sageDeep.withOpacity(0.3)),
                        ),
                        child: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.sageDeep),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => BookingScreen(sitter: sitter)),
                          ),
                          child: const Text('Book Now'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _circleIconButton(IconData icon, VoidCallback onTap, {Color color = AppColors.ink}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: AppColors.white.withOpacity(0.85), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, size: 17, color: color),
      ),
    );
  }
}
