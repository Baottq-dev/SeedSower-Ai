import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:seedsower_ai/core/di/providers.dart';
import 'package:seedsower_ai/core/router/app_router.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.languageLabel),
            subtitle: Text(locale.languageCode == 'vi'
                ? 'Tiếng Việt'
                : 'English'),
            trailing: Switch(
              value: locale.languageCode == 'en',
              onChanged: (_) {
                ref.read(localeProvider.notifier).toggle();
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.memory),
            title: Text(l10n.deviceInfoTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.deviceInfo),
          ),
          ListTile(
            leading: const Icon(Icons.psychology),
            title: Text(l10n.memorySettingsTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.memorySettings),
          ),
        ],
      ),
    );
  }
}
