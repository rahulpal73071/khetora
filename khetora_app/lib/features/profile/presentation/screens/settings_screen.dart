import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _languages = [('en', 'English'), ('hi', 'हिन्दी'), ('pa', 'ਪੰਜਾਬੀ')];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Language', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          ..._languages.map((lang) {
            final (code, label) = lang;
            return RadioListTile<String>(
              value: code,
              groupValue: currentLocale.languageCode,
              title: Text(label),
              activeColor: AppColors.primary,
              onChanged: (value) => ref.read(localeProvider.notifier).setLocale(value!),
            );
          }),
          const Divider(height: 40),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About Khetora'),
            subtitle: const Text('Version 1.0.0'),
          ),
        ],
      ),
    );
  }
}
