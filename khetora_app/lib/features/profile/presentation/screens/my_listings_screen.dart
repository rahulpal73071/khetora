import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../equipment_rental/providers/equipment_provider.dart';
import '../../../land_leasing/providers/land_provider.dart';
import '../../../marketplace/providers/marketplace_provider.dart';

/// Shows everything the current user has listed, across all three modules,
/// as three tabs - reusing the same repositories the public list screens use.
class MyListingsScreen extends ConsumerWidget {
  const MyListingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Listings'),
          bottom: const TabBar(tabs: [Tab(text: 'Land'), Tab(text: 'Equipment'), Tab(text: 'Crops')]),
        ),
        body: TabBarView(
          children: [
            Consumer(builder: (context, ref, _) {
              final listingsAsync = ref.watch(myLandListingsProvider);
              return listingsAsync.when(
                loading: () => const LoadingSpinner(),
                error: (e, _) => const EmptyStateWidget(title: 'Could not load listings', subtitle: 'Please try again later.'),
                data: (listings) => listings.isEmpty
                    ? const EmptyStateWidget(icon: Icons.landscape_outlined, title: 'No land listings yet', subtitle: 'List your farmland from the Land tab.')
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: listings.length,
                        itemBuilder: (context, i) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text(listings[i].title),
                            subtitle: Text('${listings[i].village}, ${listings[i].district} • ${listings[i].areaInAcres} acres'),
                            trailing: listings[i].isLeased ? const Chip(label: Text('Leased')) : Text('₹${listings[i].expectedRentPerAcre.toStringAsFixed(0)}/acre', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                            onTap: () => context.push(AppRoutes.landDetail.replaceFirst(':id', listings[i].id.toString())),
                          ),
                        ),
                      ),
              );
            }),
            Consumer(builder: (context, ref, _) {
              final listingsAsync = ref.watch(myEquipmentListingsProvider);
              return listingsAsync.when(
                loading: () => const LoadingSpinner(),
                error: (e, _) => const EmptyStateWidget(title: 'Could not load listings', subtitle: 'Please try again later.'),
                data: (listings) => listings.isEmpty
                    ? const EmptyStateWidget(icon: Icons.agriculture_outlined, title: 'No equipment listed yet', subtitle: 'List your equipment from the Equipment tab.')
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: listings.length,
                        itemBuilder: (context, i) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text(listings[i].title),
                            subtitle: Text('${listings[i].village}, ${listings[i].district}'),
                            trailing: Text('₹${listings[i].price.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                            onTap: () => context.push(AppRoutes.equipmentDetail.replaceFirst(':id', listings[i].id.toString())),
                          ),
                        ),
                      ),
              );
            }),
            Consumer(builder: (context, ref, _) {
              final listingsAsync = ref.watch(myCropListingsProvider);
              return listingsAsync.when(
                loading: () => const LoadingSpinner(),
                error: (e, _) => const EmptyStateWidget(title: 'Could not load listings', subtitle: 'Please try again later.'),
                data: (listings) => listings.isEmpty
                    ? const EmptyStateWidget(icon: Icons.grass_outlined, title: 'No crops listed yet', subtitle: 'List your crop from the Crops tab.')
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: listings.length,
                        itemBuilder: (context, i) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text(listings[i].cropName),
                            subtitle: Text('${listings[i].village}, ${listings[i].district} • ${listings[i].quantity} ${listings[i].quantityUnit}'),
                            trailing: Text('₹${listings[i].expectedPricePerUnit.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                            onTap: () => context.push(AppRoutes.cropDetail.replaceFirst(':id', listings[i].id.toString())),
                          ),
                        ),
                      ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
