import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';
import 'package:seedsower_ai/features/conversation/presentation/screens/chat_screen.dart';
import 'package:seedsower_ai/features/conversation/presentation/screens/home_screen.dart';
import 'package:seedsower_ai/features/onboarding/presentation/screens/device_info_screen.dart';
import 'package:seedsower_ai/features/onboarding/presentation/screens/model_download_screen.dart';
import 'package:seedsower_ai/features/settings/presentation/screens/settings_screen.dart';

/// Route path constants.
abstract final class AppRoutes {
  static const String home = '/';
  static const String settings = '/settings';
  static const String deviceInfo = '/device-info';
  // Placeholders for future sprints:
  static const String onboarding = '/onboarding';
  static const String chat = '/chat';
  static const String missions = '/missions';
  static const String farm = '/farm';
  static const String progress = '/progress';
}

/// GoRouter provider.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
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
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text(AppLocalizations.of(context).pageNotFound),
      ),
    ),
  );
});
