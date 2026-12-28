/// Frame rate measured over a sliding one-second window.
class FrameStats {
  final List<Duration> _window = [];
  int total = 0;

  void add(Duration timestamp) {
    total++;
    _window.add(timestamp);
    _window.removeWhere((t) => timestamp - t >= const Duration(seconds: 1));
  }

  int get fps => _window.length;

  void reset() {
    total = 0;
    _window.clear();
  }
}
