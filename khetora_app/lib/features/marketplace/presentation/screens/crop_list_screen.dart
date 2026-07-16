import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../providers/marketplace_provider.dart';
import '../widgets/crop_card.dart';

class CropListScreen extends ConsumerStatefulWidget {
  const CropListScreen({super.key});

  @override
  ConsumerState<CropListScreen> createState() => _CropListScreenState();
}

class _CropListScreenState extends ConsumerState<CropListScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels > _scrollController.position.maxScrollExtent - 300) {
        ref.read(cropListProvider.notifier).loadMore();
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
    final state = ref.watch(cropListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Crop Marketplace')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createCropListing),
        icon: const Icon(Icons.add),
        label: const Text('Sell Crop'),
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(CropListState state) {
    if (state.isLoading && state.listings.isEmpty) return const ShimmerList();
    if (state.errorMessage != null && state.listings.isEmpty) {
      return ErrorStateWidget(message: state.errorMessage!, onRetry: () => ref.read(cropListProvider.notifier).loadInitial());
    }
    if (state.listings.isEmpty) {
      return const EmptyStateWidget(icon: Icons.grass_outlined, title: 'No crops listed yet', subtitle: 'Try adjusting your filters, or check back later.');
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(cropListProvider.notifier).refresh(),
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
          return CropCard(listing: listing, onTap: () => context.push(AppRoutes.cropDetail.replaceFirst(':id', listing.id.toString())));
        },
      ),
    );
  }
}
