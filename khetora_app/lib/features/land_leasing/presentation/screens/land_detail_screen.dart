import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../chat/data/repository/chat_repository.dart';
import '../../providers/land_provider.dart';

class LandDetailScreen extends ConsumerWidget {
  final int listingId;
  const LandDetailScreen({super.key, required this.listingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(landDetailProvider(listingId));

    return Scaffold(
      body: detailAsync.when(
        loading: () => const LoadingSpinner(),
        error: (error, _) => ErrorStateWidget(
          message: DioClient.toApiException(error).message,
          onRetry: () => ref.refresh(landDetailProvider(listingId)),
        ),
        data: (listing) {
          final currentUser = ref.watch(authProvider).user;
          final isOwner = currentUser?.id == listing.owner;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.share_outlined),
                    onPressed: () => Share.share('Check out this land listing on Khetora: ${listing.title}, ${listing.village}'),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: listing.media.isNotEmpty
                      ? PageView(
                          children: listing.media
                              .where((m) => m.mediaType == 'image')
                              .map((m) => CachedNetworkImage(imageUrl: m.file, fit: BoxFit.cover))
                              .toList(),
                        )
                      : Container(color: AppColors.surface, child: const Icon(Icons.landscape_outlined, size: 64)),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(listing.title, style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 18, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text('${listing.village}, ${listing.district}, ${listing.state}', style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _statsGrid(listing),
                      const SizedBox(height: 24),
                      Text('Description', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(listing.description ?? '', style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 24),
                      Text('Field Details', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      _detailRow('Water Source', listing.waterSource ?? '-'),
                      _detailRow('Soil Type', listing.soilType),
                      _detailRow('Road Access', (listing.hasRoadAccess ?? false) ? 'Yes' : 'No'),
                      _detailRow('Previous Crop', listing.previousCrop?.isNotEmpty == true ? listing.previousCrop! : '-'),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: detailAsync.maybeWhen(
        data: (listing) {
          final currentUser = ref.watch(authProvider).user;
          final isOwner = currentUser?.id == listing.owner;
          if (isOwner) return null;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Call',
                      icon: Icons.call_outlined,
                      outlined: true,
                      onPressed: () => launchUrl(Uri.parse('tel:${listing.ownerPhone}')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Chat',
                      icon: Icons.chat_bubble_outline,
                      onPressed: () async {
                        if (listing.owner == null) return;
                        final conversation = await ref.read(chatRepositoryProvider).startConversation(
                              recipientId: listing.owner!,
                              listingType: 'land',
                              listingId: listing.id,
                            );
                        if (context.mounted) {
                          context.push(
                            AppRoutes.chatRoom.replaceFirst(':conversationId', conversation.id.toString()),
                            extra: {'otherUserName': listing.ownerName ?? ''},
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        orElse: () => null,
      ),
    );
  }

  Widget _statsGrid(listing) {
    return Row(
      children: [
        Expanded(child: _statTile('Area', '${listing.areaInAcres} acres')),
        Expanded(child: _statTile('Rent/Acre', '₹${listing.expectedRentPerAcre.toStringAsFixed(0)}')),
        Expanded(child: _statTile('Duration', '${listing.leaseDurationValue} ${listing.leaseDurationUnit}')),
      ],
    );
  }

  Widget _statTile(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primaryDark)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
