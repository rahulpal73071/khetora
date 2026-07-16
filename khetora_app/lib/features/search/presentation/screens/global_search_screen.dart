import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../equipment_rental/data/repository/equipment_repository.dart';
import '../../../equipment_rental/presentation/widgets/equipment_card.dart';
import '../../../land_leasing/data/repository/land_repository.dart';
import '../../../land_leasing/presentation/widgets/land_listing_card.dart';
import '../../../marketplace/data/repository/marketplace_repository.dart';
import '../../../marketplace/presentation/widgets/crop_card.dart';
import '../../../equipment_rental/providers/equipment_provider.dart';
import '../../../land_leasing/providers/land_provider.dart';
import '../../../marketplace/providers/marketplace_provider.dart';
/// Single search box across all three listing types (Land / Equipment /
/// Crop), per the spec's "Global Search" requirement. Queries all three
/// repositories in parallel and renders results in tabs.
class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  bool _isSearching = false;

  Future<void> _search(String query) async {
    setState(() {
      _query = query;
      _isSearching = query.trim().isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: TextField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Search land, equipment, crops...', border: InputBorder.none),
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
            onSubmitted: _search,
          ),
          bottom: const TabBar(tabs: [Tab(text: 'Land'), Tab(text: 'Equipment'), Tab(text: 'Crops')]),
        ),
        body: !_isSearching
            ? const EmptyStateWidget(icon: Icons.search, title: 'Search Khetora', subtitle: 'Find land, equipment, or crops near you.')
            : TabBarView(
                children: [
                  _LandResults(query: _query),
                  _EquipmentResults(query: _query),
                  _CropResults(query: _query),
                ],
              ),
      ),
    );
  }
}

class _LandResults extends ConsumerWidget {
  final String query;
  const _LandResults({required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder(
      future: ref.read(landRepositoryProvider).fetchListings(filters: LandListingFilters(search: query)),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final results = snapshot.data!.results;
        if (results.isEmpty) return const EmptyStateWidget(title: 'No land listings found', subtitle: 'Try a different search term.');
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: results.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) => LandListingCard(listing: results[i], onTap: () => context.push(AppRoutes.landDetail.replaceFirst(':id', results[i].id.toString()))),
        );
      },
    );
  }
}

class _EquipmentResults extends ConsumerWidget {
  final String query;
  const _EquipmentResults({required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder(
      future: ref.read(equipmentRepositoryProvider).fetchListings(filters: EquipmentFilters(search: query)),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final results = snapshot.data!.results;
        if (results.isEmpty) return const EmptyStateWidget(title: 'No equipment found', subtitle: 'Try a different search term.');
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: results.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) => EquipmentCard(listing: results[i], onTap: () => context.push(AppRoutes.equipmentDetail.replaceFirst(':id', results[i].id.toString()))),
        );
      },
    );
  }
}

class _CropResults extends ConsumerWidget {
  final String query;
  const _CropResults({required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder(
      future: ref.read(marketplaceRepositoryProvider).fetchListings(filters: CropFilters(search: query)),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final results = snapshot.data!.results;
        if (results.isEmpty) return const EmptyStateWidget(title: 'No crops found', subtitle: 'Try a different search term.');
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: results.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) => CropCard(listing: results[i], onTap: () => context.push(AppRoutes.cropDetail.replaceFirst(':id', results[i].id.toString()))),
        );
      },
    );
  }
}
