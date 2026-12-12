import 'package:cloth_stock/core/l10n.dart';
import 'package:cloth_stock/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('primary button shows its label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: Text(context.l.addStock),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Add stock'), findsOneWidget);
  });
}
