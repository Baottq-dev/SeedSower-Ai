import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Manages network connectivity checks and wakelock for downloads.
class ConnectivityService {
  ConnectivityService({
    Connectivity? connectivity,
  }) : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  /// Whether the device currently has Wi-Fi connectivity.
  Future<bool> isWifiConnected() async {
    final results = await _connectivity.checkConnectivity();
    return results.contains(ConnectivityResult.wifi);
  }

  /// Whether the device has any internet connection (Wi-Fi or mobile data).
  Future<bool> hasConnection() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((r) =>
        r == ConnectivityResult.wifi ||
        r == ConnectivityResult.mobile ||
        r == ConnectivityResult.ethernet);
  }

  /// Stream of connectivity changes. Emits `true` when connected, `false` when not.
  Stream<bool> onConnectivityChanged() {
    return _connectivity.onConnectivityChanged.map((results) {
      return results.any((r) =>
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.ethernet);
    });
  }

  /// Enable wakelock to prevent screen sleep during download.
  Future<void> enableWakelock() async {
    await WakelockPlus.enable();
  }

  /// Disable wakelock after download completes.
  Future<void> disableWakelock() async {
    await WakelockPlus.disable();
  }
}
