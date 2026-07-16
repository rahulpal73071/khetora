import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../providers/land_provider.dart';
import '../widgets/land_listing_card.dart';

class LandListScreen extends ConsumerStatefulWidget {
  const LandListScreen({super.key});

  @override
  ConsumerState<LandListScreen> createState() => _LandListScreenState();
}

class _LandListScreenState extends ConsumerState<LandListScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels > _scrollController.position.maxScrollExtent - 300) {
        ref.read(landListProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(landListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Land Listings'),
        actions: [
          IconButton(icon: const Icon(Icons.map_outlined), onPressed: () => context.push(AppRoutes.landMap)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createLandListing),
        icon: const Icon(Icons.add),
        label: const Text('List Land'),
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(LandListState state) {
    if (state.isLoading && state.listings.isEmpty) return const ShimmerList();
    if (state.errorMessage != null && state.listings.isEmpty) {
      return ErrorStateWidget(message: state.errorMessage!, onRetry: () => ref.read(landListProvider.notifier).loadInitial());
    }
    if (state.listings.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.landscape_outlined,
        title: 'No land listings found',
        subtitle: 'Try adjusting your filters, or check back later.',
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(landListProvider.notifier).refresh(),
      child: ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        itemCount: state.listings.length + (state.hasNext ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          if (index >= state.listings.length) {
            return const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Center(child: CircularProgressIndicator()));
          }
          final listing = state.listings[index];
          return LandListingCard(
            listing: listing,
            onTap: () => context.push(AppRoutes.landDetail.replaceFirst(':id', listing.id.toString())),
          );
        },
      ),
    );
  }
}
