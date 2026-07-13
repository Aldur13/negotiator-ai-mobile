import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _baseUrlKey = 'backend_base_url';

class BackendSettings {
  final String? baseUrl;

  const BackendSettings({this.baseUrl});

  bool get isConfigured => baseUrl != null && baseUrl!.isNotEmpty;

  BackendSettings copyWith({String? baseUrl}) =>
      BackendSettings(baseUrl: baseUrl ?? this.baseUrl);
}

class SettingsNotifier extends Notifier<BackendSettings> {
  @override
  BackendSettings build() {
    _load();
    return const BackendSettings();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString(_baseUrlKey);
    state = BackendSettings(baseUrl: url);
  }

  Future<void> setBaseUrl(String url) async {
    final trimmed = url.trim().replaceAll(RegExp(r'/+$'), '');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, trimmed);
    state = state.copyWith(baseUrl: trimmed);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, BackendSettings>(SettingsNotifier.new);
