import 'package:flutter/services.dart';
import 'package:seedsower_ai/core/constants/app_constants.dart';

/// Device tier classification based on total RAM.
enum DeviceTier {
  tier1Standard, // 6GB device (5-7GB reported)
  tier2Optimal, // 8GB+ device (7GB+ reported)
  tier3Basic, // 4GB device (3-5GB reported)
  unsupported, // <3GB
}

/// Device memory information from Android ActivityManager.
class DeviceMemoryInfo {
  const DeviceMemoryInfo({
    required this.totalRamBytes,
    required this.availableRamBytes,
    required this.tier,
    required this.isLowMemory,
  });

  final int totalRamBytes;
  final int availableRamBytes;
  final DeviceTier tier;
  final bool isLowMemory;

  double get totalRamGb => totalRamBytes / (1024 * 1024 * 1024);
  double get availableRamGb => availableRamBytes / (1024 * 1024 * 1024);
}

/// Service to detect device RAM and classify tier via platform channel.
class DeviceInfoService {
  DeviceInfoService({MethodChannel? channel})
      : _channel = channel ??
            const MethodChannel('com.seedsower.seedsower_ai/device_info');

  final MethodChannel _channel;

  /// Fetches memory info from Android ActivityManager.
  Future<DeviceMemoryInfo> getMemoryInfo() async {
    final result = await _channel.invokeMapMethod<String, dynamic>(
      'getMemoryInfo',
    );

    if (result == null) {
      return const DeviceMemoryInfo(
        totalRamBytes: 0,
        availableRamBytes: 0,
        tier: DeviceTier.unsupported,
        isLowMemory: true,
      );
    }

    final totalRam = result['totalRam'] as int? ?? 0;
    final availableRam = result['availableRam'] as int? ?? 0;
    final isLowMemory = result['isLowMemory'] as bool? ?? true;

    return DeviceMemoryInfo(
      totalRamBytes: totalRam,
      availableRamBytes: availableRam,
      tier: classifyTier(totalRam),
      isLowMemory: isLowMemory,
    );
  }

  /// Pure function: classify tier based on total RAM bytes.
  ///
  /// Separated from platform channel for easy unit testing.
  static DeviceTier classifyTier(int totalRamBytes) {
    if (totalRamBytes >= AppConstants.tier2MinRamBytes) {
      return DeviceTier.tier2Optimal;
    }
    if (totalRamBytes >= AppConstants.tier1MinRamBytes) {
      return DeviceTier.tier1Standard;
    }
    if (totalRamBytes >= AppConstants.tier3MinRamBytes) {
      return DeviceTier.tier3Basic;
    }
    return DeviceTier.unsupported;
  }
}
