import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../providers/equipment_provider.dart';
import '../widgets/equipment_card.dart';

class EquipmentListScreen extends ConsumerStatefulWidget {
  const EquipmentListScreen({super.key});

  @override
  ConsumerState<EquipmentListScreen> createState() => _EquipmentListScreenState();
}

class _EquipmentListScreenState extends ConsumerState<EquipmentListScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels > _scrollController.position.maxScrollExtent - 300) {
        ref.read(equipmentListProvider.notifier).loadMore();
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
    final state = ref.watch(equipmentListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Equipment for Rent')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createEquipmentListing),
        icon: const Icon(Icons.add),
        label: const Text('List Equipment'),
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(EquipmentListState state) {
    if (state.isLoading && state.listings.isEmpty) return const ShimmerList();
    if (state.errorMessage != null && state.listings.isEmpty) {
      return ErrorStateWidget(message: state.errorMessage!, onRetry: () => ref.read(equipmentListProvider.notifier).loadInitial());
    }
    if (state.listings.isEmpty) {
      return const EmptyStateWidget(icon: Icons.agriculture_outlined, title: 'No equipment found', subtitle: 'Try adjusting your filters, or check back later.');
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(equipmentListProvider.notifier).refresh(),
      child: ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        itemCount: state.listings.length + (state.hasNext ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index >= state.listings.length) {
            return const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Center(child: CircularProgressIndicator()));
          }
          final listing = state.listings[index];
          return EquipmentCard(listing: listing, onTap: () => context.push(AppRoutes.equipmentDetail.replaceFirst(':id', listing.id.toString())));
        },
      ),
    );
  }
}
