import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/utils/device_info_provider.dart';

/// Current locale notifier — defaults to Vietnamese.
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('vi');

  void setLocale(Locale locale) {
    state = locale;
  }

  void toggle() {
    state = state.languageCode == 'vi' ? const Locale('en') : const Locale('vi');
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

/// App initialization: waits for critical services to be ready.
final appInitProvider = FutureProvider<void>((ref) async {
  await ref.watch(deviceMemoryInfoProvider.future);
});
