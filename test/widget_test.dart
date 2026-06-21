import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapomatic_mobile/core/routing/app_router.dart';

void main() {
  testWidgets('dashboard renders primary modules', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: appRouter)),
    );
    await tester.pumpAndSettle();
    expect(find.text('KAPOMATIC'), findsWidgets);
    expect(find.text('Inventory'), findsWidgets);
    expect(find.text('Customers'), findsWidgets);
  });
}
