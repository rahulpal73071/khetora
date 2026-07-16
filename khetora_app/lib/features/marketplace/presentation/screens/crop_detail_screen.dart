import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../chat/data/repository/chat_repository.dart';
import '../../providers/marketplace_provider.dart';

class CropDetailScreen extends ConsumerWidget {
  final int listingId;
  const CropDetailScreen({super.key, required this.listingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(cropDetailProvider(listingId));

    return Scaffold(
      body: detailAsync.when(
        loading: () => const LoadingSpinner(),
        error: (error, _) => ErrorStateWidget(message: DioClient.toApiException(error).message, onRetry: () => ref.refresh(cropDetailProvider(listingId))),
        data: (listing) => CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 240,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: listing.images.isNotEmpty
                    ? PageView(children: listing.images.map((img) => CachedNetworkImage(imageUrl: img.image, fit: BoxFit.cover)).toList())
                    : Container(color: AppColors.surface, child: const Icon(Icons.grass_outlined, size: 64)),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${listing.cropName}${listing.variety?.isNotEmpty == true ? " • ${listing.variety}" : ""}', style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.location_on_outlined, size: 18, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text('${listing.village}, ${listing.district}, ${listing.state}'),
                    ]),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(child: _statTile('Quantity', '${listing.quantity} ${listing.quantityUnit}')),
                      Expanded(child: _statTile('Price', '₹${listing.expectedPricePerUnit.toStringAsFixed(0)}/${listing.quantityUnit}')),
                      Expanded(child: _statTile('Harvest', DateFormat('d MMM').format(listing.harvestDate))),
                    ]),
                    const SizedBox(height: 20),
                    Text('Description', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(listing.description?.isNotEmpty == true ? listing.description! : 'No additional details provided.'),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: detailAsync.maybeWhen(
        data: (listing) {
          final isOwner = ref.watch(authProvider).user?.id == listing.seller;
          if (isOwner) return null;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(child: PrimaryButton(label: 'Call', icon: Icons.call_outlined, outlined: true, onPressed: () => launchUrl(Uri.parse('tel:${listing.sellerPhone}')))),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    label: 'Chat',
                    icon: Icons.chat_bubble_outline,
                    onPressed: () async {
                      if (listing.seller == null) return;
                      final conversation = await ref.read(chatRepositoryProvider).startConversation(recipientId: listing.seller!, listingType: 'crop', listingId: listing.id);
                      if (context.mounted) {
                        context.push(AppRoutes.chatRoom.replaceFirst(':conversationId', conversation.id.toString()), extra: {'otherUserName': listing.sellerName ?? ''});
                      }
                    },
                  ),
                ),
              ]),
            ),
          );
        },
        orElse: () => null,
      ),
    );
  }

  Widget _statTile(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primaryDark), textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ]),
    );
  }
}
