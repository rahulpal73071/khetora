import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';

/// Four large, icon-led shortcuts front-and-center on Home, per the spec:
/// Lease Land / Rent Equipment / Sell Crop / Buy Crop.
class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.landscape_outlined, 'Lease Land', () => context.push(AppRoutes.landList)),
      (Icons.agriculture_outlined, 'Rent Equipment', () => context.push(AppRoutes.equipmentList)),
      (Icons.sell_outlined, 'Sell Crop', () => context.push(AppRoutes.createCropListing)),
      (Icons.shopping_basket_outlined, 'Buy Crop', () => context.push(AppRoutes.cropList)),
    ];

    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: actions
          .map((action) => InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: action.$3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(color: AppColors.primarySurface, shape: BoxShape.circle),
                      child: Icon(action.$1, color: AppColors.primary, size: 26),
                    ),
                    const SizedBox(height: 6),
                    Text(action.$2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                  ],
                ),
              ))
          .toList(),
    );
  }
}
