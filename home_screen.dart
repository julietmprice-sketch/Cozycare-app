import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/sitter.dart';
import '../../services/firestore_service.dart';
import '../../widgets/common.dart';
import 'sitter_profile_screen.dart';

class HomeScreen extends StatelessWidget {
  final String parentFirstName;
  final VoidCallback onSeeAllTapped;

  const HomeScreen({super.key, required this.parentFirstName, required this.onSeeAllTapped});

  static const _categories = [
    ('Infant Care', Icons.child_care_rounded),
    ('Homework Help', Icons.menu_book_rounded),
    ('Crafts', Icons.palette_rounded),
    ('Sports', Icons.sports_soccer_rounded),
    ('Pet Friendly', Icons.pets_rounded),
    ('Overnight', Icons.nightlight_round),
  ];

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();

    return ListView(
      padding: const EdgeInsets.only(bottom: 12),
      children: [
        // ---- Hero ----
        Container(
          margin: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              colors: [AppColors.blush, AppColors.cream],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good evening, $parentFirstName', style: AppTextStyles.body(size: 13, weight: FontWeight.w700, color: AppColors.sageDeep)),
              const SizedBox(height: 6),
              Text('Trusted care,\ncozy moments.', style: AppTextStyles.display(size: 26)),
              const SizedBox(height: 14),
              InkWell(
                onTap: onSeeAllTapped,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.search_rounded, size: 16, color: AppColors.inkSoft),
                      const SizedBox(width: 8),
                      Text('Find a sitter for tonight', style: AppTextStyles.body(size: 14, color: AppColors.inkSoft)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ---- Categories ----
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text('Browse by need', style: AppTextStyles.display(size: 17)),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final (label, icon) = _categories[i];
              return SizedBox(
                width: 84,
                child: Column(
                  children: [
                    Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [BoxShadow(color: AppColors.ink.withOpacity(0.06), blurRadius: 10)],
                      ),
                      child: Icon(icon, color: AppColors.sageDeep, size: 22),
                    ),
                    const SizedBox(height: 6),
                    Text(label, textAlign: TextAlign.center, style: AppTextStyles.caption(size: 11, color: AppColors.ink)),
                  ],
                ),
              );
            },
          ),
        ),

        // ---- Available now ----
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Row(
            children: [
              Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.sageDeep, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text('Available now', style: AppTextStyles.display(size: 17)),
            ],
          ),
        ),
        StreamBuilder<List<Sitter>>(
          stream: firestore.watchApprovedSitters(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Center(child: CircularProgressIndicator(color: AppColors.sageDeep)),
              );
            }
            final sitters = snapshot.data!.where((s) => s.availableNow).toList();
            if (sitters.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Text('No sitters available right now — check back soon.', style: AppTextStyles.caption()),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: sitters
                    .map((s) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SitterRowCard(
                            sitter: s,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => SitterProfileScreen(sitterId: s.id)),
                            ),
                          ),
                        ))
                    .toList(),
              ),
            );
          },
        ),
      ],
    );
  }
}
