import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../data/models/crop_listing_model.dart';

class CropCard extends StatelessWidget {
  final CropListingModel listing;
  final VoidCallback onTap;

  const CropCard({super.key, required this.listing, required this.onTap});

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
                ? CachedNetworkImage(imageUrl: listing.coverImage!, fit: BoxFit.cover)
                : Container(color: AppColors.surface, child: const Icon(Icons.grass_outlined, size: 48, color: AppColors.textHint)),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${listing.cropName}${listing.variety?.isNotEmpty == true ? " • ${listing.variety}" : ""}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('${listing.village}, ${listing.district}', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${listing.quantity} ${listing.quantityUnit}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text('₹${listing.expectedPricePerUnit.toStringAsFixed(0)}/${listing.quantityUnit}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Harvest: ${DateFormat('d MMM yyyy').format(listing.harvestDate)}', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
