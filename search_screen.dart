import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/sitter.dart';
import '../../services/firestore_service.dart';
import '../../widgets/common.dart';
import 'sitter_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  static const _quickFilters = ['CPR Certified', 'Under \$20/hr', '5.0 rated', 'Available today'];
  final Set<String> _activeFilters = {};

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('Find a sitter')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Search by name or skill',
                    prefixIcon: Icon(Icons.search_rounded, size: 20, color: AppColors.inkSoft),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 32,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _quickFilters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final f = _quickFilters[i];
                      final active = _activeFilters.contains(f);
                      return ChoiceChip(
                        label: Text(f),
                        selected: active,
                        onSelected: (sel) => setState(() => sel ? _activeFilters.add(f) : _activeFilters.remove(f)),
                        labelStyle: AppTextStyles.caption(size: 12.5, color: active ? AppColors.white : AppColors.sageDeep),
                        selectedColor: AppColors.sageDeep,
                        backgroundColor: AppColors.white,
                        shape: StadiumBorder(side: BorderSide(color: AppColors.sageDeep.withOpacity(0.3))),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Sitter>>(
              stream: firestore.watchApprovedSitters(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.sageDeep));
                }
                var sitters = snapshot.data!;
                if (_query.isNotEmpty) {
                  sitters = sitters.where((s) => s.name.toLowerCase().contains(_query.toLowerCase())).toList();
                }
                if (_activeFilters.contains('CPR Certified')) {
                  sitters = sitters.where((s) => s.cprCertified).toList();
                }
                if (_activeFilters.contains('Under \$20/hr')) {
                  sitters = sitters.where((s) => s.rate < 20).toList();
                }
                if (_activeFilters.contains('5.0 rated')) {
                  sitters = sitters.where((s) => s.rating >= 5.0).toList();
                }
                if (_activeFilters.contains('Available today')) {
                  sitters = sitters.where((s) => s.availableNow).toList();
                }
                if (sitters.isEmpty) {
                  return Center(child: Text('No sitters match those filters.', style: AppTextStyles.caption()));
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: sitters.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => SitterRowCard(
                    sitter: sitters[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => SitterProfileScreen(sitterId: sitters[i].id)),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
