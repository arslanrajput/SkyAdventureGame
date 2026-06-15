import 'dart:io';

import 'package:image/image.dart' as img;

/// Builds app-icon.png — Pip peeking over a rope bridge on a sky background.
void main() {
  final mascotFile = File('assets/images/mascot.png');
  if (!mascotFile.existsSync()) {
    stderr.writeln('Missing assets/images/mascot.png');
    exit(1);
  }

  final mascot = img.decodePng(mascotFile.readAsBytesSync());
  if (mascot == null) {
    stderr.writeln('Could not decode mascot.png');
    exit(1);
  }

  const size = 1024;
  final canvas = img.Image(width: size, height: size);

  for (var y = 0; y < size; y++) {
    final t = y / size;
    final r = (0xD0 + (0xEA - 0xD0) * t).round();
    final g = (0xEF + (0xF6 - 0xEF) * t).round();
    final color = img.ColorRgb8(r, g, 255);
    for (var x = 0; x < size; x++) {
      canvas.setPixel(x, y, color);
    }
  }

  _drawPlatform(canvas, 72, 748, 196, 72);
  _drawPlatform(canvas, 756, 748, 196, 72);

  const bridgeY = 722;
  for (var i = 0; i < 13; i++) {
    if (i.isOdd) continue;
    final x = 268 + i * 38;
    img.fillRect(
      canvas,
      x1: x,
      y1: bridgeY,
      x2: x + 30,
      y2: bridgeY + 14,
      color: img.ColorRgb8(255, 159, 67),
    );
  }

  final scaled = img.copyResize(mascot, width: 580, height: 580);
  img.compositeImage(
    canvas,
    scaled,
    dstX: (size - 580) ~/ 2,
    dstY: 360,
  );

  _drawStar(canvas, 700, 390, 36);

  final output = File('assets/images/app-icon.png');
  output.writeAsBytesSync(img.encodePng(canvas));
  stdout.writeln('Wrote ${output.path}');
}

void _drawPlatform(img.Image canvas, int x, int y, int w, int h) {
  img.fillRect(
    canvas,
    x1: x,
    y1: y,
    x2: x + w,
    y2: y + 14,
    color: img.ColorRgb8(92, 184, 92),
  );
  img.fillRect(
    canvas,
    x1: x,
    y1: y + 14,
    x2: x + w,
    y2: y + h,
    color: img.ColorRgba8(92, 184, 92, 140),
  );
}

void _drawStar(img.Image canvas, int cx, int cy, int radius) {
  img.fillCircle(
    canvas,
    x: cx,
    y: cy,
    radius: radius,
    color: img.ColorRgb8(255, 213, 79),
  );
}
