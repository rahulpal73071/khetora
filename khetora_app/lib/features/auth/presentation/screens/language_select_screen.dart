import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/cache/hive_service.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';

/// First-run screen: pick English / हिन्दी / ਪੰਜਾਬੀ. Deliberately visual and
/// icon-led (a globe + three big buttons) so it's usable before the user has
/// read a single word of any language.
class LanguageSelectScreen extends ConsumerStatefulWidget {
  const LanguageSelectScreen({super.key});

  @override
  ConsumerState<LanguageSelectScreen> createState() => _LanguageSelectScreenState();
}

class _LanguageSelectScreenState extends ConsumerState<LanguageSelectScreen> {
  String _selected = 'en';

  static const _options = [
    ('en', 'English', 'English'),
    ('hi', 'हिन्दी', 'Hindi'),
    ('pa', 'ਪੰਜਾਬੀ', 'Punjabi'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const Icon(Icons.agriculture_rounded, size: 88, color: AppColors.primary),
              const SizedBox(height: 16),
              const Text('Khetora', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primary)),
              const SizedBox(height: 8),
              const Text('Select your language / भाषा चुनें / ਭਾਸ਼ਾ ਚੁਣੋ', textAlign: TextAlign.center),
              const SizedBox(height: 40),
              ..._options.map((option) {
                final (code, label, _) = option;
                final isSelected = _selected == code;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() => _selected = code),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primarySurface : AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isSelected ? AppColors.primary : AppColors.cardBorder, width: isSelected ? 2 : 1),
                      ),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: isSelected ? AppColors.primary : AppColors.textPrimary),
                      ),
                    ),
                  ),
                );
              }),
              const Spacer(),
              PrimaryButton(
                label: 'Continue',
                onPressed: () async {
                  await ref.read(localeProvider.notifier).setLocale(_selected);
                  await HiveService.setHasSeenLanguageSelect(true);
                  if (context.mounted) context.go(AppRoutes.phoneLogin);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
