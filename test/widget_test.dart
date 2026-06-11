import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_advanture_game/app.dart';
import 'package:sky_advanture_game/theme/app_theme.dart';

void main() {
  testWidgets('SkyTrail app loads home screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(480, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const SkyTrailApp(),
      ),
    );
    await tester.pump();

    expect(find.text('SkyTrail Adventure'), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
  });
}
