import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapomatic_mobile/core/routing/app_router.dart';
import 'package:kapomatic_mobile/l10n/app_localizations.dart';

void main() {
  testWidgets('dashboard renders primary modules', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: appRouter,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('KAPOMATIC'), findsWidgets);
    expect(find.text('Inventory'), findsWidgets);
    expect(find.text('Customers'), findsWidgets);
  });
}
