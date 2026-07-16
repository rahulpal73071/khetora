import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../data/repository/saved_listing_repository.dart';

final savedListingsProvider = FutureProvider.autoDispose((ref) async {
  return ref.watch(savedListingRepositoryProvider).fetchSaved();
});

const _routeForType = {
  'land': AppRoutes.landDetail,
  'equipment': AppRoutes.equipmentDetail,
  'crop': AppRoutes.cropDetail,
};

const _labelForType = {'land': 'Land Listing', 'equipment': 'Equipment', 'crop': 'Crop Listing'};

class SavedListingsScreen extends ConsumerWidget {
  const SavedListingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedAsync = ref.watch(savedListingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Listings')),
      body: savedAsync.when(
        loading: () => const LoadingSpinner(),
        error: (e, _) => const EmptyStateWidget(title: 'Could not load saved listings', subtitle: 'Please try again later.'),
        data: (saved) {
          if (saved.isEmpty) {
            return const EmptyStateWidget(icon: Icons.bookmark_border_outlined, title: 'No saved listings', subtitle: 'Tap the save icon on any listing to bookmark it here.');
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: saved.length,
            itemBuilder: (context, i) {
              final item = saved[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text('${_labelForType[item.listingType] ?? item.listingType} #${item.objectId}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      await ref.read(savedListingRepositoryProvider).unsave(item.id);
                      ref.invalidate(savedListingsProvider);
                    },
                  ),
                  onTap: () {
                    final route = _routeForType[item.listingType];
                    if (route != null) context.push(route.replaceFirst(':id', item.objectId.toString()));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
