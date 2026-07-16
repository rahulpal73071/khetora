import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.primarySurface,
                  backgroundImage: user?.profilePhoto != null ? NetworkImage(user!.profilePhoto!) : null,
                  child: user?.profilePhoto == null ? const Icon(Icons.person, size: 48, color: AppColors.primary) : null,
                ),
                const SizedBox(height: 12),
                Text(user?.fullName.isNotEmpty == true ? user!.fullName : 'Add your name', style: Theme.of(context).textTheme.titleLarge),
                Text('+91 ${user?.phoneNumber ?? ""}', style: Theme.of(context).textTheme.bodyMedium),
                if (user?.village.isNotEmpty == true) Text('${user!.village}, ${user.district}', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                OutlinedButton.icon(onPressed: () => context.push(AppRoutes.editProfile), icon: const Icon(Icons.edit_outlined, size: 18), label: const Text('Edit Profile')),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _menuTile(context, Icons.list_alt_outlined, 'My Listings', () => context.push(AppRoutes.myListings)),
          _menuTile(context, Icons.bookmark_border_outlined, 'Saved Listings', () => context.push(AppRoutes.savedListingsPath)),
          _menuTile(context, Icons.notifications_none_rounded, 'Notifications', () => context.push(AppRoutes.notifications)),
          _menuTile(context, Icons.settings_outlined, 'Settings', () => context.push(AppRoutes.settings)),
          const SizedBox(height: 20),
          _menuTile(
            context,
            Icons.logout_rounded,
            'Logout',
            () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to log out?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Logout')),
                  ],
                ),
              );
              if (confirmed == true) {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go(AppRoutes.phoneLogin);
              }
            },
            color: AppColors.error,
          ),
        ],
      ),
    );
  }

  Widget _menuTile(BuildContext context, IconData icon, String label, VoidCallback onTap, {Color? color}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: color ?? AppColors.primary),
        title: Text(label, style: TextStyle(fontWeight: FontWeight.w500, color: color)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
        onTap: onTap,
      ),
    );
  }
}
