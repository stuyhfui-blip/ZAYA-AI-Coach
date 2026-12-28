import 'dart:async';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../engines/analytics_engine/session_report.dart';
import '../../engines/biomechanics/joint_angles.dart';
import '../../engines/body_tracking/body_tracker.dart';
import '../../engines/coaching_engine/coach.dart';
import '../../engines/exercise_engine/exercise_definition.dart';
import '../../engines/form_analysis/form_analyzer.dart';
import '../../engines/movement_engine/movement_analyzer.dart';
import '../../engines/pose_engine/mediapipe_pose_estimator.dart';
import '../../engines/pose_engine/ml_kit_pose_estimator.dart';
import '../../engines/pose_engine/pose_estimator.dart';
import '../../engines/repetition_engine/rep_counter.dart';

/// Live skeleton and inference diagnostics. Portrait only.
class PoseLabScreen extends StatefulWidget {
  const PoseLabScreen({super.key});

  @override
  State<PoseLabScreen> createState() => _PoseLabScreenState();
}

class _PoseLabScreenState extends State<PoseLabScreen> {
  PoseEstimator _estimator = MlKitPoseEstimator();
  bool _mediaPipe = false;
  final BodyTracker _tracker = BodyTracker();
  TrackedBody? _body;
  bool _smoothing = true;
  bool _showAngles = false;
  bool _squatMode = false;
  ExerciseDefinition _exercise = squat;
  final List<Rep> _history = [];
  RepCounter _reps = RepCounter(squat);
  String _feedback = 'Sideways to camera, full body in view.';
  final MovementAnalyzer _movement = MovementAnalyzer();
  Map<String, double> _angles = const {};
  final Map<String, AngleStats> _angleStats = {};
  int _totalLatency = 0;
  final Stopwatch _clock = Stopwatch()..start();
  CameraController? _controller;
  List<Landmark> _landmarks = const [];
  Point<double> _imageSize = const Point(1, 1);
  String? _error;
  bool _busy = false;
  bool _front = true;
  bool _opening = false;
  int _latency = 0;
  int _processed = 0;
  int _dropped = 0;

  @override
  void initState() {
    super.initState();
    unawaited(SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp]));
    unawaited(_open());
  }

  Future<void> _open() async {
    if (_opening) return;
    _opening = true;
    try {
      final old = _controller;
      _controller = null;
      if (mounted) setState(() => _landmarks = const []);
      await old?.dispose();
      while (_busy) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      await _estimator.dispose();
      _estimator =
          _mediaPipe ? MediaPipePoseEstimator() : MlKitPoseEstimator();
      _error = null;
      await _estimator.initialize();
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _error = 'No camera found.';
        return;
      }
      final wanted =
          _front ? CameraLensDirection.front : CameraLensDirection.back;
      final camera = cameras.firstWhere((c) => c.lensDirection == wanted,
          orElse: () => cameras.first);
      final controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _controller = controller;
      _error = null;
      _processed = 0;
      _dropped = 0;
      _totalLatency = 0;
      _tracker.reset();
      _movement.reset();
      _reps = RepCounter(_exercise);
      _history.clear();
      _feedback = 'Sideways to camera, full body in view.';
      _angleStats.clear();
      _angles = const {};
      _body = null;
      await controller.startImageStream(
          (image) => unawaited(_onFrame(image, camera.sensorOrientation)));
    } on Exception catch (e) {
      _error = '$e';
    } finally {
      _opening = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _onFrame(CameraImage image, int rotation) async {
    if (_busy) {
      _dropped++;
      return;
    }
    _busy = true;
    final start = _clock.elapsed;
    try {
      final plane = image.planes.first;
      final result = await _estimator.estimatePose(PoseImage(
        bytes: plane.bytes,
        width: image.width,
        height: image.height,
        bytesPerRow: plane.bytesPerRow,
        rotation: rotation,
        time: start,
      ));
      if (!mounted) return;
      final turned = rotation == 90 || rotation == 270;
      setState(() {
        _imageSize = Point(
          (turned ? image.height : image.width).toDouble(),
          (turned ? image.width : image.height).toDouble(),
        );
        _body = _tracker.update(result, _imageSize.y, _imageSize.x);
        _landmarks = _smoothing ? _body!.landmarks : result;
        _angles = jointAngles(_body!.landmarks);
        _angles.forEach(
            (id, a) => _angleStats.putIfAbsent(id, AngleStats.new).add(a, start));
        _movement.add(_angles, start);
        // 2D knee angles are meaningless from the front.
        final front = _body!.orientation == BodyOrientation.frontOrBack;
        final rep = _reps.add(front ? const {} : _angles, start);
        if (_reps.takeRejected()) {
          _feedback = 'Lost sight of you mid-rep. It was not counted.';
        }
        if (rep != null) {
          _history.add(rep);
          _feedback = '${repFeedback(rep, analyzeRep(rep, _exercise))}\n'
              'Last rep lowest ${_exercise.joint}: ${rep.minAngle.round()}°';
        }
        _latency = (_clock.elapsed - start).inMilliseconds;
        _processed++;
        _totalLatency += _latency;
      });
    } on Exception catch (e) {
      if (mounted) setState(() => _error = 'Pose error: $e');
    } finally {
      _busy = false;
    }
  }

  /// Value and velocity; "-" when not measurable.
  String _describe(String id) {
    final value = _angles[id];
    if (value == null) return '-';
    final s = _angleStats[id]!;
    return '${value.round()}° (${s.velocity?.round() ?? '-'}°/s)';
  }

  String _angleReport() {
    final last = _movement.last;
    final lines = <String>[
      'Phase: ${_movement.phase.name}',
      if (last != null)
        'Last: ${last.phase.name} ${last.range.round()}° in '
            '${(last.duration.inMilliseconds / 1000).toStringAsFixed(1)} s',
      'Trunk: ${_describe('trunk')}',
    ];
    for (final joint in ['Elbow', 'Shoulder', 'Hip', 'Knee', 'Ankle']) {
      final l = _angles['left$joint'];
      final r = _angles['right$joint'];
      final diff = l == null || r == null ? '-' : '${(l - r).abs().round()}°';
      lines.add('$joint  L ${_describe('left$joint')}\n'
          '    R ${_describe('right$joint')}  diff $diff');
    }
    return lines.join('\n');
  }

  String _squatReport() {
    final warning =
        cameraWarning(_angles, _body?.orientation ?? BodyOrientation.unknown,
        _exercise.joint);
    return '${_exercise.name}\n'
        'Reps: ${_reps.complete}   Incomplete: ${_reps.incomplete}\n'
        'State: ${_reps.state}   ${_exercise.joint}: '
        '${(_angles['left${_exercise.joint}'] ?? _angles['right${_exercise.joint}'])?.round() ?? '-'}°\n'
        '${warning ?? _feedback}';
  }

  Future<void> _copyReport() async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(
      text: sessionReport(
        provider: _mediaPipe ? 'MediaPipe' : 'ML Kit',
        reps: _history,
        exercise: _exercise.name,
        joint: _exercise.joint.toLowerCase(),
        latencyMs: _processed == 0 ? 0 : _totalLatency ~/ _processed,
        processed: _processed,
        dropped: _dropped,
      ),
    ));
    messenger.showSnackBar(const SnackBar(content: Text('Report copied.')));
  }

  @override
  void dispose() {
    unawaited(SystemChrome.setPreferredOrientations(DeviceOrientation.values));
    unawaited(_controller?.dispose());
    unawaited(_estimator.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final mean = _landmarks.isEmpty
        ? 0.0
        : _landmarks.fold(0.0, (s, l) => s + l.presence) / _landmarks.length;
    return Scaffold(
      appBar: AppBar(title: Text('Pose Lab (${_mediaPipe ? 'MediaPipe' : 'ML Kit'})')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: controller == null
                  ? Text(_error ?? 'Starting...')
                  : CameraPreview(
                      controller,
                      child: CustomPaint(
                        painter: _Skeleton(_landmarks, _imageSize,
                            controller.description.lensDirection ==
                                CameraLensDirection.front),
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              _error ??
                  (_squatMode ? _squatReport() : null) ??
                  (_showAngles ? _angleReport() : null) ??
                  'Landmarks: ${_landmarks.length}   '
                      'Presence: ${mean.toStringAsFixed(2)}\n'
                      'Latency: $_latency ms   Average: '
                      '${_processed == 0 ? 0 : _totalLatency ~/ _processed} ms\n'
                      'Processed: $_processed   Dropped: $_dropped\n'
                      'Stability: ${_body?.stability.toStringAsFixed(2) ?? '-'}   '
                      'View: ${_body?.orientation.name ?? '-'}',
            ),
          ),
          FilledButton.tonal(
            onPressed: () => setState(() {
              _squatMode = !_squatMode;
              _reps = RepCounter(_exercise);
              _history.clear();
              _feedback = 'Sideways to camera, full body in view.';
            }),
            child: Text(_squatMode ? 'Stop coach' : 'Start coach'),
          ),
          if (_squatMode)
            TextButton(
              onPressed: () => setState(() {
                _exercise = _exercise == squat ? pushUp : squat;
                _reps = RepCounter(_exercise);
                _history.clear();
                _feedback = 'Sideways to camera, full body in view.';
              }),
              child: Text('Exercise: ${_exercise.name}'),
            ),
          if (_squatMode)
            TextButton(
              onPressed: _copyReport,
              child: const Text('Copy report'),
            ),
          TextButton(
            onPressed: () => setState(() {
              _showAngles = !_showAngles;
              _angleStats.clear();
              _angles = const {};
            }),
            child: Text(_showAngles ? 'Show diagnostics' : 'Show angles'),
          ),
          TextButton(
            onPressed: () => setState(() => _smoothing = !_smoothing),
            child: Text('Smoothing: ${_smoothing ? 'on' : 'off'}'),
          ),
          OutlinedButton(
            onPressed: () {
              if (_opening) return;
              _mediaPipe = !_mediaPipe;
              unawaited(_open());
            },
            child: const Text('Switch engine'),
          ),
          FilledButton(
            onPressed: () {
              _front = !_front;
              unawaited(_open());
            },
            child: const Text('Switch camera'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _Skeleton extends CustomPainter {
  _Skeleton(this.landmarks, this.image, this.mirror);

  final List<Landmark> landmarks;
  final Point<double> image;
  final bool mirror;

  static final List<(String, String)> _bones = [
    ('leftShoulder', 'rightShoulder'),
    ('leftHip', 'rightHip'),
    for (final side in ['left', 'right']) ...[
      ('${side}Shoulder', '${side}Elbow'),
      ('${side}Elbow', '${side}Wrist'),
      ('${side}Shoulder', '${side}Hip'),
      ('${side}Hip', '${side}Knee'),
      ('${side}Knee', '${side}Ankle'),
    ],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.tealAccent
      ..strokeWidth = 3;
    final points = <String, Offset>{};
    for (final l in landmarks) {
      if ((l.visibility ?? l.presence) < 0.5) continue;
      final p = toView(l.x, l.y,
          image: image,
          view: Point(size.width, size.height),
          mirror: mirror);
      points[l.id] = Offset(p.x, p.y);
      canvas.drawCircle(Offset(p.x, p.y), 4, paint);
    }
    for (final (a, b) in _bones) {
      final from = points[a];
      final to = points[b];
      if (from != null && to != null) canvas.drawLine(from, to, paint);
    }
  }

  @override
  bool shouldRepaint(_Skeleton old) => old.landmarks != landmarks;
}
