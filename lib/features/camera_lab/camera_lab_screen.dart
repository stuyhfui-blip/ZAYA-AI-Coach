import 'dart:async';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../../engines/camera_engine/frame_stats.dart';
import '../../engines/camera_engine/low_light.dart';

/// Live preview and diagnostics. Frames are counted, never stored or sent.
class CameraLabScreen extends StatefulWidget {
  const CameraLabScreen({super.key});

  @override
  State<CameraLabScreen> createState() => _CameraLabScreenState();
}

class _CameraLabScreenState extends State<CameraLabScreen>
    with WidgetsBindingObserver {
  final FrameStats _stats = FrameStats();
  final Stopwatch _clock = Stopwatch()..start();
  List<CameraDescription> _cameras = const [];
  CameraController? _controller;
  Timer? _refresh;
  String? _error;
  int _index = 0;
  double? _luma;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted) setState(() {});
    });
    unawaited(_open());
  }

  Future<void> _open() async {
    if (_opening) return;
    _opening = true;
    CameraController? next;
    try {
      await _close();
      if (_cameras.isEmpty) _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        _error = 'No camera found.';
        return;
      }
      next = CameraController(
        _cameras[_index],
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await next.initialize();
      if (!mounted) {
        await next.dispose();
        return;
      }
      _stats.reset();
      _luma = null;
      await next.startImageStream((image) {
        _stats.add(_clock.elapsed);
        // Sample brightness on every 10th frame to keep the callback cheap.
        if (_stats.total % 10 != 1) return;
        final plane = image.planes.first;
        _luma = meanLuma(
          plane.bytes,
          width: image.width,
          height: image.height,
          bytesPerRow: plane.bytesPerRow,
        );
      });
      _controller = next;
      _error = null;
    } on CameraException catch (e) {
      await next?.dispose();
      _error = '${e.code}: ${e.description ?? 'camera error'}';
    } finally {
      _opening = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _close() async {
    final old = _controller;
    _controller = null;
    if (mounted) setState(() {});
    await old?.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive && _controller != null) {
      unawaited(_close());
    } else if (state == AppLifecycleState.resumed &&
        _controller == null &&
        _error == null) {
      unawaited(_open());
    }
  }

  void _switchCamera() {
    if (_opening || _cameras.length < 2) return;
    _index = (_index + 1) % _cameras.length;
    unawaited(_open());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refresh?.cancel();
    unawaited(_controller?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final size = controller?.value.previewSize;
    return Scaffold(
      appBar: AppBar(title: const Text('Camera Lab')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: controller != null
                  ? CameraPreview(controller)
                  : Text(_error ?? 'Starting camera...'),
            ),
          ),
          if (controller != null && (_luma ?? 255) < lowLightThreshold)
            const Text(
              'Low light: move to a brighter place.',
              style: TextStyle(color: Colors.orange),
            ),
          if (controller != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Lens: ${controller.description.lensDirection.name}\n'
                'Resolution: ${size?.width.toInt()} x ${size?.height.toInt()}\n'
                'Sensor orientation: ${controller.description.sensorOrientation}°\n'
                'FPS: ${_stats.fps}   Frames: ${_stats.total}\n'
                'Brightness: ${_luma?.round() ?? '-'}',
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton(
              onPressed: _error != null ? _open : _switchCamera,
              child: Text(_error != null ? 'Retry' : 'Switch camera'),
            ),
          ),
        ],
      ),
    );
  }
}
