import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/core/constants/model_manifest.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';

/// Singleton provider for DeviceInfoService.
final deviceInfoServiceProvider = Provider<DeviceInfoService>((ref) {
  return DeviceInfoService();
});

/// Cached device memory info — fetched once, reused everywhere.
final deviceMemoryInfoProvider = FutureProvider<DeviceMemoryInfo>((ref) async {
  final service = ref.watch(deviceInfoServiceProvider);
  return service.getMemoryInfo();
});

/// Model manifest based on detected device tier.
final tierManifestProvider = FutureProvider<TierManifest>((ref) async {
  final memInfo = await ref.watch(deviceMemoryInfoProvider.future);
  return getManifestForTier(memInfo.tier);
});
