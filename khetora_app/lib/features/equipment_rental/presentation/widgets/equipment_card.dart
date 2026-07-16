import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../data/models/equipment_model.dart';

const _categoryIcons = {
  'tractor': Icons.agriculture,
  'rotavator': Icons.settings,
  'harvester': Icons.grass,
  'seeder': Icons.spa_outlined,
  'sprayer': Icons.water_drop_outlined,
  'cultivator': Icons.terrain,
  'laser_leveller': Icons.straighten,
  'thresher': Icons.blender_outlined,
};

class EquipmentCard extends StatelessWidget {
  final EquipmentModel listing;
  final VoidCallback onTap;

  const EquipmentCard({super.key, required this.listing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
            child: SizedBox(
              width: 110,
              height: 110,
              child: listing.coverImage != null
                  ? CachedNetworkImage(imageUrl: listing.coverImage!, fit: BoxFit.cover)
                  : Container(
                      color: AppColors.primarySurface,
                      child: Icon(_categoryIcons[listing.category] ?? Icons.agriculture, size: 40, color: AppColors.primary),
                    ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(listing.title, style: Theme.of(context).textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(listing.categoryDisplay ?? listing.category, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                      Expanded(child: Text(' ${listing.village}, ${listing.district}', style: Theme.of(context).textTheme.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                  const Spacer(),
                  Text('₹${listing.price.toStringAsFixed(0)} / ${listing.pricingUnit.replaceAll('per_', '')}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
