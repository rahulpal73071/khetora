import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../../core/network/dio_client.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../providers/chat_provider.dart';

class ConversationListScreen extends ConsumerWidget {
  const ConversationListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsAsync = ref.watch(conversationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: conversationsAsync.when(
        loading: () => const LoadingSpinner(),
        error: (error, _) => ErrorStateWidget(message: DioClient.toApiException(error).message, onRetry: () => ref.invalidate(conversationsProvider)),
        data: (conversations) {
          if (conversations.isEmpty) {
            return const EmptyStateWidget(icon: Icons.chat_bubble_outline, title: 'No conversations yet', subtitle: 'Start a chat from a land, equipment, or crop listing.');
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(conversationsProvider),
            child: ListView.separated(
              itemCount: conversations.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 76),
              itemBuilder: (context, index) {
                final conversation = conversations[index];
                final otherUser = conversation.otherParticipant;
                return ListTile(
                  leading: CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primarySurface,
                    backgroundImage: otherUser?.profilePhoto != null ? NetworkImage(otherUser!.profilePhoto!) : null,
                    child: otherUser?.profilePhoto == null ? const Icon(Icons.person, color: AppColors.primary) : null,
                  ),
                  title: Text(otherUser?.fullName.isNotEmpty == true ? otherUser!.fullName : 'Khetora User', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(conversation.lastMessage?.text ?? 'Say hello 👋', maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (conversation.lastMessageAt != null) Text(timeago.format(conversation.lastMessageAt!, locale: 'en_short'), style: Theme.of(context).textTheme.bodyMedium),
                      if (conversation.unreadCount > 0) ...[
                        const SizedBox(height: 4),
                        CircleAvatar(radius: 9, backgroundColor: AppColors.primary, child: Text('${conversation.unreadCount}', style: const TextStyle(fontSize: 10, color: Colors.white))),
                      ],
                    ],
                  ),
                  onTap: () => context.push(
                    AppRoutes.chatRoom.replaceFirst(':conversationId', conversation.id.toString()),
                    extra: {'otherUserName': otherUser?.fullName ?? ''},
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
