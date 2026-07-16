import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../mandi/providers/mandi_provider.dart';

class HomeMandiCard extends ConsumerWidget {
  const HomeMandiCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pricesAsync = ref.watch(mandiPricesProvider);

    return Container(
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.cardBorder)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Today's Mandi Prices", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                TextButton(onPressed: () => context.push(AppRoutes.mandi), child: const Text('See all')),
              ],
            ),
          ),
          pricesAsync.when(
            loading: () => const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator())),
            error: (_, __) => const Padding(padding: EdgeInsets.all(16), child: Text('Prices unavailable right now', style: TextStyle(color: AppColors.textSecondary))),
            data: (prices) {
              final top = prices.take(4).toList();
              if (top.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('No prices available for your area yet.', style: TextStyle(color: AppColors.textSecondary)));
              return Column(
                children: top
                    .map((p) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text(p.commodity, maxLines: 1, overflow: TextOverflow.ellipsis)),
                              Text('₹${p.modalPrice.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                            ],
                          ),
                        ))
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
