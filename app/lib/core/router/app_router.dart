import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';
import 'package:seedsower_ai/features/conversation/presentation/screens/chat_screen.dart';
import 'package:seedsower_ai/features/memory/presentation/screens/memory_settings_screen.dart';
import 'package:seedsower_ai/features/missions/domain/models/mission.dart';
import 'package:seedsower_ai/features/missions/presentation/screens/mission_list_screen.dart';
import 'package:seedsower_ai/features/missions/presentation/screens/mission_play_screen.dart';
import 'package:seedsower_ai/features/onboarding/presentation/providers/model_download_provider.dart';
import 'package:seedsower_ai/features/onboarding/presentation/screens/device_info_screen.dart';
import 'package:seedsower_ai/features/onboarding/presentation/screens/model_download_screen.dart';
import 'package:seedsower_ai/features/settings/presentation/screens/settings_screen.dart';
import 'package:seedsower_ai/features/shell/main_shell.dart';
import 'package:seedsower_ai/features/vocabulary/presentation/screens/morning_harvest_screen.dart';
import 'package:seedsower_ai/features/vocabulary/presentation/screens/vocabulary_list_screen.dart';

/// Route path constants.
abstract final class AppRoutes {
  static const String home = '/';
  static const String settings = '/settings';
  static const String memorySettings = '/settings/memory';
  static const String deviceInfo = '/device-info';
  static const String onboarding = '/onboarding';
  static const String chat = '/chat';
  static const String missions = '/missions';
  static const String farm = '/farm';
  static const String progress = '/progress';
  static const String review = '/review';
  static const String vocabulary = '/vocabulary';
}

/// GoRouter provider.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.onboarding,
    redirect: (context, state) async {
      // Only intercept the onboarding route.
      if (state.uri.path != AppRoutes.onboarding) return null;

      // If all models are already downloaded (or skipped), go straight to home.
      try {
        final ready = await ref.read(allModelsReadyProvider.future);
        final skipped = await ref.read(downloadSkippedProvider.future);
        if (ready || skipped) return AppRoutes.home;
      } catch (_) {
        // On any error, fall through to onboarding screen.
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const MainShell(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.memorySettings,
        builder: (context, state) => const MemorySettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.deviceInfo,
        builder: (context, state) => const DeviceInfoScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const ModelDownloadScreen(),
      ),
      GoRoute(
        path: AppRoutes.chat,
        builder: (context, state) => const ChatScreen(),
      ),
      GoRoute(
        path: AppRoutes.missions,
        builder: (context, state) => const MissionListScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.missions}/:missionId',
        builder: (context, state) {
          final missionId = state.pathParameters['missionId']!;
          final levelName = state.uri.queryParameters['level'] ?? 'a1';
          final level = CefrLevel.values.byName(levelName);
          return MissionPlayScreen(missionId: missionId, level: level);
        },
      ),
      GoRoute(
        path: AppRoutes.review,
        builder: (context, state) => const MorningHarvestScreen(),
      ),
      GoRoute(
        path: AppRoutes.vocabulary,
        builder: (context, state) => const VocabularyListScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text(AppLocalizations.of(context).pageNotFound),
      ),
    ),
  );
});
