import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../land_leasing/presentation/widgets/land_listing_card.dart';
import '../../../land_leasing/providers/land_provider.dart';

/// Preview strip of the most recent land listings on Home, with a "See all"
/// link into the full Land Listings screen. Kept to land for now since it's
/// the flagship module - equipment/crop previews follow the same pattern
/// and can be added as additional horizontal sections.
class LatestListingsSection extends ConsumerWidget {
  const LatestListingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(landListProvider);
    final preview = state.listings.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Latest Listings', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            TextButton(onPressed: () => context.push(AppRoutes.landList), child: const Text('See all')),
          ],
        ),
        const SizedBox(height: 8),
        if (state.isLoading && preview.isEmpty)
          const SizedBox(height: 220, child: Center(child: CircularProgressIndicator()))
        else
          SizedBox(
            height: 250,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: preview.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) => SizedBox(
                width: 260,
                child: LandListingCard(listing: preview[index], onTap: () => context.push(AppRoutes.landDetail.replaceFirst(':id', preview[index].id.toString()))),
              ),
            ),
          ),
      ],
    );
  }
}
