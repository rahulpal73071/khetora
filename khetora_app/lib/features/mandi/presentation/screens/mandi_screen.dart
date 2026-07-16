import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../data/repository/mandi_repository.dart';
import '../../providers/mandi_provider.dart';

class MandiScreen extends ConsumerStatefulWidget {
  const MandiScreen({super.key});

  @override
  ConsumerState<MandiScreen> createState() => _MandiScreenState();
}

class _MandiScreenState extends ConsumerState<MandiScreen> {
  final _stateController = TextEditingController();
  final _districtController = TextEditingController();
  final _commodityController = TextEditingController();

  void _applyFilters() {
    ref.read(mandiFilterProvider.notifier).state = MandiFilters(
      state: _stateController.text.trim().isEmpty ? null : _stateController.text.trim(),
      district: _districtController.text.trim().isEmpty ? null : _districtController.text.trim(),
      commodity: _commodityController.text.trim().isEmpty ? null : _commodityController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pricesAsync = ref.watch(mandiPricesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Today's Mandi Prices")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(children: [
                  Expanded(child: _filterField(_commodityController, 'Crop / Commodity')),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _filterField(_districtController, 'District')),
                  const SizedBox(width: 10),
                  Expanded(child: _filterField(_stateController, 'State')),
                ]),
              ],
            ),
          ),
          Expanded(
            child: pricesAsync.when(
              loading: () => const ShimmerList(itemCount: 8),
              error: (error, _) => ErrorStateWidget(message: DioClient.toApiException(error).message, onRetry: () => ref.invalidate(mandiPricesProvider)),
              data: (prices) {
                if (prices.isEmpty) {
                  return const EmptyStateWidget(icon: Icons.storefront_outlined, title: 'No prices found', subtitle: 'Try a different crop, district, or state.');
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(mandiPricesProvider),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: prices.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final price = prices[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('${price.commodity}${price.variety?.isNotEmpty == true ? " (${price.variety})" : ""}', style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${price.market}, ${price.district} • ${DateFormat('d MMM').format(price.priceDate)}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('₹${price.modalPrice.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 15)),
                            Text('₹${price.minPrice.toStringAsFixed(0)} - ₹${price.maxPrice.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(labelText: label, isDense: true),
      onSubmitted: (_) => _applyFilters(),
      textInputAction: TextInputAction.search,
    );
  }
}
