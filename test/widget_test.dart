import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sky_advanture_game/app.dart';
import 'package:sky_advanture_game/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('SkyTrail app loads home screen after splash', (tester) async {
    await tester.binding.setSurfaceSize(const Size(480, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const SkyTrailApp(),
      ),
    );

    expect(find.text('SkyTrail Adventure'), findsWidgets);

    await tester.pump(const Duration(milliseconds: 3200));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Play'), findsOneWidget);
    expect(find.textContaining('Guide Pip across'), findsOneWidget);
  });
}
