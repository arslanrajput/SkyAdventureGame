import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sky_advanture_game/app.dart';
import 'package:sky_advanture_game/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(
    MaterialApp(
      title: 'SkyTrail Adventure',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const SkyTrailApp(),
    ),
  );
}
