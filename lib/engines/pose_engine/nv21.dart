import 'dart:typed_data';

/// Splits a tightly packed NV21 frame (Y, then interleaved V/U) into planes.
/// The MediaPipe plugin mis-reads interleaved chroma, so it gets planar U and V.
({Uint8List y, Uint8List u, Uint8List v}) splitNv21(
    Uint8List nv21, int width, int height) {
  final ySize = width * height;
  final chroma = ySize ~/ 4;
  final u = Uint8List(chroma);
  final v = Uint8List(chroma);
  for (var i = 0; i < chroma; i++) {
    v[i] = nv21[ySize + i * 2];
    u[i] = nv21[ySize + i * 2 + 1];
  }
  return (y: Uint8List.sublistView(nv21, 0, ySize), u: u, v: v);
}
