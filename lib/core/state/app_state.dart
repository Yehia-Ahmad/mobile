import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  const AppSettings({this.darkMode = false, this.language = 'en'});
  final bool darkMode;
  final String language;

  AppSettings copyWith({bool? darkMode, String? language}) => AppSettings(
    darkMode: darkMode ?? this.darkMode,
    language: language ?? this.language,
  );
}

class AppSettingsNotifier extends Notifier<AppSettings> {
  AppSettingsNotifier([this.initialSettings = const AppSettings()]);

  final AppSettings initialSettings;

  @override
  AppSettings build() => initialSettings;

  Future<void> toggleTheme() async {
    state = state.copyWith(darkMode: !state.darkMode);
    (await SharedPreferences.getInstance()).setBool(
      'dark_mode',
      state.darkMode,
    );
  }

  Future<void> setLanguage(String value) async {
    state = state.copyWith(language: value);
    (await SharedPreferences.getInstance()).setString('language', value);
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);
