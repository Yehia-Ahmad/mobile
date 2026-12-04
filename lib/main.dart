import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/notifications/push_notifications.dart';
import 'core/state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeFirebase();
  final preferences = await SharedPreferences.getInstance();
  final initialSettings = AppSettings(
    darkMode: preferences.getBool('dark_mode') ?? true,
    language: preferences.getString('language') ?? 'ar',
  );
  final container = ProviderContainer(
    overrides: [
      appSettingsProvider.overrideWith(
        () => AppSettingsNotifier(initialSettings),
      ),
      orderNotificationsProvider.overrideWith(
        () => OrderNotificationsNotifier(
          preferences.getBool(orderNotificationsEnabledKey) ?? true,
        ),
      ),
    ],
  );
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const KapomaticApp(),
    ),
  );
  unawaited(container.read(orderNotificationsProvider.notifier).start());
}
