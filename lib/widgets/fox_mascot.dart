import 'package:flutter/material.dart';

/// Pip the fox — uses the official mascot artwork from the design kit.
class FoxMascot extends StatelessWidget {
  const FoxMascot({super.key, this.size = 220});

  final double size;

  static const _asset = 'assets/images/mascot.png';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      _asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, _, _) => SizedBox(width: size, height: size),
    );
  }
}
