import 'package:shared_preferences/shared_preferences.dart';

/// Persists download progress to SharedPreferences for resume-on-restart.
///
/// Keys are scoped by model filename to avoid collisions:
/// - `dl_{fileName}_bytes` — bytes downloaded so far
/// - `dl_{fileName}_complete` — whether the model is fully downloaded + verified
/// - `dl_skipped` — user chose to skip download (text-only mode)
class DownloadPersistence {
  DownloadPersistence({required SharedPreferences prefs}) : _prefs = prefs;

  final SharedPreferences _prefs;

  // -- Per-model state --

  /// Bytes downloaded so far for [fileName].
  int getBytesDownloaded(String fileName) {
    return _prefs.getInt(_bytesKey(fileName)) ?? 0;
  }

  /// Persist bytes downloaded so far.
  Future<void> setBytesDownloaded(String fileName, int bytes) async {
    await _prefs.setInt(_bytesKey(fileName), bytes);
  }

  /// Whether this model has been fully downloaded and verified.
  bool isComplete(String fileName) {
    return _prefs.getBool(_completeKey(fileName)) ?? false;
  }

  /// Mark this model as complete (or not).
  Future<void> setComplete(String fileName, {required bool complete}) async {
    await _prefs.setBool(_completeKey(fileName), complete);
  }

  /// Clear download state for a single model (e.g. after corruption).
  Future<void> clear(String fileName) async {
    await _prefs.remove(_bytesKey(fileName));
    await _prefs.remove(_completeKey(fileName));
  }

  /// Clear all download state (reset everything).
  Future<void> clearAll() async {
    final keys = _prefs.getKeys().where(
          (k) => k.startsWith('dl_'),
        );
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  // -- Skip state --

  /// Whether the user has chosen to skip model downloads.
  bool wasDownloadSkipped() {
    return _prefs.getBool(_kSkipped) ?? false;
  }

  /// Set the skip flag.
  Future<void> setDownloadSkipped({required bool skipped}) async {
    await _prefs.setBool(_kSkipped, skipped);
  }

  // -- Key helpers --

  static String _bytesKey(String fileName) => 'dl_${fileName}_bytes';
  static String _completeKey(String fileName) => 'dl_${fileName}_complete';
  static const String _kSkipped = 'dl_skipped';
}
