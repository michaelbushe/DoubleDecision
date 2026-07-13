// Generates the app-icon source images used by flutter_launcher_icons and
// flutter_native_splash. Pure Dart (package:image) so it runs on any platform
// with no native dependencies.
//
//   dart run tool/generate_icons.dart
//
// Outputs:
//   assets/icon/icon.png             1024x1024, full icon with background
//   assets/icon/icon_foreground.png  1024x1024, transparent, motif in the
//                                    Android adaptive-icon safe zone
//   assets/icon/icon_monochrome.png  1024x1024, white motif for themed icons
//
// The motif represents the task itself: a "useful field of view" ring with a
// central target and one peripheral sign — the two decisions of Double
// Decision.
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int size = 1024;

// Brand colours (match lib/theme.dart).
final bg = img.ColorRgba8(0x25, 0x63, 0xEB, 0xFF); // route-sign blue
final amber = img.ColorRgba8(0xF5, 0x9E, 0x0B, 0xFF);
final white = img.ColorRgba8(0xFF, 0xFF, 0xFF, 0xFF);
final faint = img.ColorRgba8(0xFF, 0xFF, 0xFF, 0x40);
final transparent = img.ColorRgba8(0, 0, 0, 0);

void main() {
  final dir = Directory('assets/icon');
  dir.createSync(recursive: true);

  // Full icon: blue field + motif sized to leave a comfortable margin.
  final full = img.Image(width: size, height: size, numChannels: 4);
  img.fill(full, color: bg);
  _drawMotif(full, scale: 0.36);
  File('assets/icon/icon.png').writeAsBytesSync(img.encodePng(full));

  // Adaptive foreground: transparent, motif inside Android's ~66% safe zone
  // (the central circle of radius ~0.33*size is always visible).
  final fg = img.Image(width: size, height: size, numChannels: 4);
  img.fill(fg, color: transparent);
  _drawMotif(fg, scale: 0.25);
  File('assets/icon/icon_foreground.png').writeAsBytesSync(img.encodePng(fg));

  // Monochrome (themed-icon) variant: white motif on transparent.
  final mono = img.Image(width: size, height: size, numChannels: 4);
  img.fill(mono, color: transparent);
  _drawMotif(mono, scale: 0.25, monochrome: true);
  File('assets/icon/icon_monochrome.png').writeAsBytesSync(img.encodePng(mono));

  stdout.writeln(
    'Wrote assets/icon/{icon,icon_foreground,icon_monochrome}.png',
  );
}

void _drawMotif(
  img.Image im, {
  required double scale,
  bool monochrome = false,
}) {
  final cx = size / 2;
  final cy = size / 2;
  final r = size * scale; // ring radius
  final ringStroke = size * 0.045;
  final ringColor = monochrome ? white : faint;
  final centerColor = white;
  final signColor = monochrome ? white : amber;

  // Useful-field-of-view ring (drawn as a thick annulus).
  _thickCircle(im, cx, cy, r, ringStroke, ringColor);

  // Eight faint spokes/ticks around the ring.
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    final x = cx + r * math.sin(a);
    final y = cy - r * math.cos(a);
    img.fillCircle(
      im,
      x: x.round(),
      y: y.round(),
      radius: (size * 0.018).round(),
      color: ringColor,
    );
  }

  // Central target (the central decision).
  img.fillCircle(
    im,
    x: cx.round(),
    y: cy.round(),
    radius: (size * 0.11).round(),
    color: centerColor,
  );

  // Peripheral sign (the peripheral decision): a filled marker on the ring,
  // upper-right, with a white outline so it reads on any background.
  final sa = math.pi / 4; // north-east
  final sx = cx + r * math.sin(sa);
  final sy = cy - r * math.cos(sa);
  img.fillCircle(
    im,
    x: sx.round(),
    y: sy.round(),
    radius: (size * 0.075).round(),
    color: white,
  );
  img.fillCircle(
    im,
    x: sx.round(),
    y: sy.round(),
    radius: (size * 0.055).round(),
    color: signColor,
  );
}

void _thickCircle(
  img.Image im,
  double cx,
  double cy,
  double r,
  double stroke,
  img.Color color,
) {
  final rOuter = (r + stroke / 2).round();
  final rInner = (r - stroke / 2).round();
  for (var y = -rOuter; y <= rOuter; y++) {
    for (var x = -rOuter; x <= rOuter; x++) {
      final d = math.sqrt(x * x + y * y);
      if (d <= rOuter && d >= rInner) {
        final px = (cx + x).round();
        final py = (cy + y).round();
        if (px >= 0 && px < size && py >= 0 && py < size) {
          im.setPixel(px, py, color);
        }
      }
    }
  }
}
