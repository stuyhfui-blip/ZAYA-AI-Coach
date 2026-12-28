import 'dart:typed_data';

/// Average brightness (0-255) of a Y (luma) plane, sampled every [step] pixels.
/// Row padding beyond [width] is ignored.
double meanLuma(
  Uint8List plane, {
  required int width,
  required int height,
  required int bytesPerRow,
  int step = 8,
}) {
  var sum = 0;
  var count = 0;
  for (var y = 0; y < height; y += step) {
    for (var x = 0; x < width; x += step) {
      final i = y * bytesPerRow + x;
      if (i >= plane.length) break;
      sum += plane[i];
      count++;
    }
  }
  return count == 0 ? 0 : sum / count;
}

/// Provisional threshold, to be tuned on real devices.
const double lowLightThreshold = 50;
