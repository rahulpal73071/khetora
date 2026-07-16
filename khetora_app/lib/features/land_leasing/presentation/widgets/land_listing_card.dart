import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../data/models/land_listing_model.dart';

class LandListingCard extends StatelessWidget {
  final LandListingModel listing;
  final VoidCallback onTap;

  const LandListingCard({super.key, required this.listing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: listing.coverImage != null
                ? CachedNetworkImage(
                    imageUrl: listing.coverImage!,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: AppColors.surface),
                    errorWidget: (_, __, ___) => Container(color: AppColors.surface, child: const Icon(Icons.landscape_outlined)),
                  )
                : Container(color: AppColors.surface, child: const Icon(Icons.landscape_outlined, size: 48, color: AppColors.textHint)),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(listing.title, style: Theme.of(context).textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    if (listing.isLeased)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppColors.textHint.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                        child: const Text('Leased', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 15, color: AppColors.textSecondary),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text('${listing.village}, ${listing.district}', style: Theme.of(context).textTheme.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    if (listing.distanceKm != null) Text('${listing.distanceKm!.toStringAsFixed(1)} km', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _chip('${listing.areaInAcres} acres'),
                    Text(
                      '₹${listing.expectedRentPerAcre.toStringAsFixed(0)}/acre',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 15),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.primaryDark, fontWeight: FontWeight.w600)),
    );
  }
}
