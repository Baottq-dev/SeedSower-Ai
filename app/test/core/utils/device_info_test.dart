import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seedsower_ai/core/utils/device_info.dart';

void main() {
  group('DeviceInfoService.classifyTier', () {
    test('12GB → tier2Optimal', () {
      expect(
        DeviceInfoService.classifyTier(12 * 1024 * 1024 * 1024),
        DeviceTier.tier2Optimal,
      );
    });

    test('8GB → tier2Optimal', () {
      expect(
        DeviceInfoService.classifyTier(8 * 1024 * 1024 * 1024),
        DeviceTier.tier2Optimal,
      );
    });

    test('7GB exact → tier2Optimal', () {
      expect(
        DeviceInfoService.classifyTier(7 * 1024 * 1024 * 1024),
        DeviceTier.tier2Optimal,
      );
    });

    test('7GB - 1 byte → tier1Standard', () {
      expect(
        DeviceInfoService.classifyTier(7 * 1024 * 1024 * 1024 - 1),
        DeviceTier.tier1Standard,
      );
    });

    test('6GB → tier1Standard', () {
      expect(
        DeviceInfoService.classifyTier(6 * 1024 * 1024 * 1024),
        DeviceTier.tier1Standard,
      );
    });

    test('5GB exact → tier1Standard', () {
      expect(
        DeviceInfoService.classifyTier(5 * 1024 * 1024 * 1024),
        DeviceTier.tier1Standard,
      );
    });

    test('5GB - 1 byte → tier3Basic', () {
      expect(
        DeviceInfoService.classifyTier(5 * 1024 * 1024 * 1024 - 1),
        DeviceTier.tier3Basic,
      );
    });

    test('4GB → tier3Basic', () {
      expect(
        DeviceInfoService.classifyTier(4 * 1024 * 1024 * 1024),
        DeviceTier.tier3Basic,
      );
    });

    test('3GB exact → tier3Basic', () {
      expect(
        DeviceInfoService.classifyTier(3 * 1024 * 1024 * 1024),
        DeviceTier.tier3Basic,
      );
    });

    test('3GB - 1 byte → unsupported', () {
      expect(
        DeviceInfoService.classifyTier(3 * 1024 * 1024 * 1024 - 1),
        DeviceTier.unsupported,
      );
    });

    test('2GB → unsupported', () {
      expect(
        DeviceInfoService.classifyTier(2 * 1024 * 1024 * 1024),
        DeviceTier.unsupported,
      );
    });

    test('0 bytes → unsupported', () {
      expect(
        DeviceInfoService.classifyTier(0),
        DeviceTier.unsupported,
      );
    });
  });

  group('DeviceInfoService.getMemoryInfo', () {
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      const channel = MethodChannel(
        'com.seedsower.seedsower_ai/device_info',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('parses valid platform response', () async {
      const channel = MethodChannel(
        'com.seedsower.seedsower_ai/device_info',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'getMemoryInfo') {
          return {
            'totalRam': 6 * 1024 * 1024 * 1024,
            'availableRam': 3 * 1024 * 1024 * 1024,
            'isLowMemory': false,
            'threshold': 200 * 1024 * 1024,
          };
        }
        return null;
      });

      final svc = DeviceInfoService(channel: channel);
      final info = await svc.getMemoryInfo();

      expect(info.totalRamBytes, 6 * 1024 * 1024 * 1024);
      expect(info.availableRamBytes, 3 * 1024 * 1024 * 1024);
      expect(info.tier, DeviceTier.tier1Standard);
      expect(info.isLowMemory, isFalse);
      expect(info.totalRamGb, closeTo(6.0, 0.01));
      expect(info.availableRamGb, closeTo(3.0, 0.01));
    });

    test('returns unsupported when platform returns null', () async {
      const channel = MethodChannel(
        'com.seedsower.seedsower_ai/device_info',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async => null);

      final svc = DeviceInfoService(channel: channel);
      final info = await svc.getMemoryInfo();

      expect(info.totalRamBytes, 0);
      expect(info.tier, DeviceTier.unsupported);
      expect(info.isLowMemory, isTrue);
    });

    test('isLowMemory flag is passed through correctly', () async {
      const channel = MethodChannel(
        'com.seedsower.seedsower_ai/device_info',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        return {
          'totalRam': 8 * 1024 * 1024 * 1024,
          'availableRam': 1 * 1024 * 1024 * 1024,
          'isLowMemory': true,
          'threshold': 500 * 1024 * 1024,
        };
      });

      final svc = DeviceInfoService(channel: channel);
      final info = await svc.getMemoryInfo();

      expect(info.tier, DeviceTier.tier2Optimal);
      expect(info.isLowMemory, isTrue);
    });
  });
}
