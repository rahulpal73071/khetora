import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../chat/data/repository/chat_repository.dart';
import '../../providers/equipment_provider.dart';

class EquipmentDetailScreen extends ConsumerWidget {
  final int listingId;
  const EquipmentDetailScreen({super.key, required this.listingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(equipmentDetailProvider(listingId));

    return Scaffold(
      body: detailAsync.when(
        loading: () => const LoadingSpinner(),
        error: (error, _) => ErrorStateWidget(message: DioClient.toApiException(error).message, onRetry: () => ref.refresh(equipmentDetailProvider(listingId))),
        data: (listing) => CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 240,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: listing.images.isNotEmpty
                    ? PageView(children: listing.images.map((img) => CachedNetworkImage(imageUrl: img.image, fit: BoxFit.cover)).toList())
                    : Container(color: AppColors.surface, child: const Icon(Icons.agriculture, size: 64)),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(listing.title, style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(listing.categoryDisplay ?? listing.category, style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 16),
                    Text('₹${listing.price.toStringAsFixed(0)} / ${listing.pricingUnit.replaceAll('per_', '')}',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    const SizedBox(height: 16),
                    Row(children: [
                      const Icon(Icons.location_on_outlined, size: 18, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text('${listing.village}, ${listing.district}, ${listing.state}'),
                    ]),
                    const SizedBox(height: 20),
                    Text('Description', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(listing.description ?? '-'),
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
          final isOwner = ref.watch(authProvider).user?.id == listing.owner;
          if (isOwner) return null;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(child: PrimaryButton(label: 'Call', icon: Icons.call_outlined, outlined: true, onPressed: () => launchUrl(Uri.parse('tel:${listing.contactPhone}')))),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    label: 'Chat',
                    icon: Icons.chat_bubble_outline,
                    onPressed: () async {
                      if (listing.owner == null) return;
                      final conversation = await ref.read(chatRepositoryProvider).startConversation(recipientId: listing.owner!, listingType: 'equipment', listingId: listing.id);
                      if (context.mounted) {
                        context.push(AppRoutes.chatRoom.replaceFirst(':conversationId', conversation.id.toString()), extra: {'otherUserName': listing.ownerName ?? ''});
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
}
