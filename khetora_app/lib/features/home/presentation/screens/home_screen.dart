import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../notifications/providers/notification_provider.dart';
import '../widgets/home_mandi_card.dart';
import '../widgets/home_weather_card.dart';
import '../widgets/latest_listings_section.dart';
import '../widgets/quick_actions_grid.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final unreadCountAsync = ref.watch(unreadNotificationCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Khetora', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(icon: const Icon(Icons.notifications_none_rounded), onPressed: () => context.push(AppRoutes.notifications)),
              unreadCountAsync.maybeWhen(
                data: (count) => count > 0
                    ? Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                          child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 9), textAlign: TextAlign.center),
                        ),
                      )
                    : const SizedBox.shrink(),
                orElse: () => const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(unreadNotificationCountProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Welcome${user?.fullName.isNotEmpty == true ? ", ${user!.fullName.split(' ').first}" : ""} 👋', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => context.push(AppRoutes.search),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.cardBorder)),
                child: const Row(children: [Icon(Icons.search, color: AppColors.textHint), SizedBox(width: 10), Text('Search land, equipment, crops...', style: TextStyle(color: AppColors.textHint))]),
              ),
            ),
            const SizedBox(height: 20),
            const HomeWeatherCard(),
            const SizedBox(height: 20),
            const QuickActionsGrid(),
            const SizedBox(height: 24),
            const HomeMandiCard(),
            const SizedBox(height: 24),
            const LatestListingsSection(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
