import 'dart:async';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/local_storage/session_store.dart';
import '../../engines/analytics_engine/session_report.dart';
import '../../engines/biomechanics/joint_angles.dart';
import '../../engines/exercise_engine/exercise_definition.dart';
import '../../engines/movement_engine/movement_analyzer.dart';
import '../../engines/pose_engine/mediapipe_pose_estimator.dart';
import '../../engines/pose_engine/ml_kit_pose_estimator.dart';
import '../../engines/pose_engine/pose_estimator.dart';
import '../../integration/future_zaya_adapter/coach_session.dart';
import '../coaching_lab/training_panel.dart';
import 'voice_coach.dart';

/// Live skeleton and inference diagnostics. Portrait only.
class PoseLabScreen extends StatefulWidget {
  const PoseLabScreen({
    this.training = false,
    this.exercise = squat,
    this.onRep,
    this.onClose,
    super.key,
  });

  final ExerciseDefinition exercise;

  /// Set by host apps: called for every complete rep.
  final VoidCallback? onRep;
  final VoidCallback? onClose;

  /// Opens with the coach running and the diagnostics hidden.
  final bool training;

  @override
  State<PoseLabScreen> createState() => _PoseLabScreenState();
}

class _PoseLabScreenState extends State<PoseLabScreen> {
  PoseEstimator _estimator = MlKitPoseEstimator();
  bool _mediaPipe = true;
  final VoiceCoach _voice = VoiceCoach();
  bool _voiceOn = true;
  late CoachSession _session = CoachSession(widget.exercise);
  bool _smoothing = true;
  bool _showAngles = false;
  bool _squatMode = false;
  final MovementAnalyzer _movement = MovementAnalyzer();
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
    _squatMode = widget.training;
    unawaited(SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp]));
    unawaited(_open());
    unawaited(_startVoice());
  }

  Future<void> _testVoice() async {
    final messenger = ScaffoldMessenger.of(context);
    final report = await _voice.test();
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(
        duration: const Duration(seconds: 15), content: Text(report)));
  }

  Future<void> _startVoice() async {
    final ready = await _voice.initialize();
    if (!mounted) return;
    if (ready) {
      if (widget.training) unawaited(_voice.say('ابدأ'));
      return;
    }
    setState(() => _voiceOn = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No Arabic voice found on this phone.')));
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
      _movement.reset();
      _session = CoachSession(_session.exercise);
      _angleStats.clear();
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
        final before = _session.reps.complete;
        _session.update(result,
            width: _imageSize.x, height: _imageSize.y, time: start);
        if (_session.reps.complete > before) widget.onRep?.call();
        _landmarks = _smoothing ? _session.body!.landmarks : result;
        _session.angles.forEach(
            (id, a) => _angleStats.putIfAbsent(id, AngleStats.new).add(a, start));
        _movement.add(_session.angles, start);
        final speech = _session.takeSpeech();
        if (speech != null && _squatMode && _voiceOn) {
          unawaited(_voice.say(speech));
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
    final value = _session.angles[id];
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
      final l = _session.angles['left$joint'];
      final r = _session.angles['right$joint'];
      final diff = l == null || r == null ? '-' : '${(l - r).abs().round()}°';
      lines.add('$joint  L ${_describe('left$joint')}\n'
          '    R ${_describe('right$joint')}  diff $diff');
    }
    return lines.join('\n');
  }

  String _squatReport() {
    return '${_session.exercise.name}\n'
        'Reps: ${_session.reps.complete}   Incomplete: ${_session.reps.incomplete}\n'
        'State: ${_session.reps.state}   ${_session.exercise.joint}: '
        '${(_session.angles['left${_session.exercise.joint}'] ?? _session.angles['right${_session.exercise.joint}'])?.round() ?? '-'}°\n'
        '${_session.message}\n'
        'Voice: ${_voice.lastSaid}';
  }

  String _report() => sessionReport(
        provider: _mediaPipe ? 'MediaPipe' : 'ML Kit',
        exercise: _session.exercise.name,
        joint: _session.exercise.raises
            ? '180-${_session.exercise.joint.toLowerCase()}'
            : _session.exercise.joint.toLowerCase(),
        reps: _session.history,
        latencyMs: _processed == 0 ? 0 : _totalLatency ~/ _processed,
        processed: _processed,
        dropped: _dropped,
      );

  /// Saves the set before anything restarts the counter.
  void _saveSet() {
    if (_session.history.isEmpty) return;
    unawaited(SessionStore.add(_report(), DateTime.now()));
    _session.history.clear();
  }

  Future<void> _copyReport() async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: _report()));
    messenger.showSnackBar(const SnackBar(content: Text('Report copied.')));
  }

  @override
  void dispose() {
    _saveSet();
    unawaited(_voice.stop());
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
      appBar: AppBar(
        leading: widget.onClose == null
            ? null
            : IconButton(
                icon: const Icon(Icons.close), onPressed: widget.onClose),
        title: Text(widget.training
            ? 'ZAYA Coach'
            : 'Pose Lab (${_mediaPipe ? 'MediaPipe' : 'ML Kit'})'),
        actions: [
          IconButton(
            tooltip: 'Voice',
            icon: Icon(_voiceOn ? Icons.volume_up : Icons.volume_off),
            onPressed: () {
              setState(() => _voiceOn = !_voiceOn);
              unawaited(_voiceOn ? _testVoice() : _voice.stop());
            },
          ),
        ],
      ),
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
          if (widget.training)
            TrainingPanel(
              exercise: _session.exercise.name,
              count: _session.reps.complete,
              incomplete: _session.reps.incomplete,
              message: _error ?? _session.message.split('\n').first,
              onChangeExercise: widget.onClose != null
                  ? null
                  : () => setState(() {
                _saveSet();
                _session = CoachSession(
                    nextExercise(_session.exercise));
                      }),
              onSwitchCamera: () {
                _saveSet();
                _front = !_front;
                unawaited(_open());
              },
              onCopyReport: _copyReport,
            )
          else ...[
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
                      'Stability: ${_session.body?.stability.toStringAsFixed(2) ?? '-'}   '
                      'View: ${_session.body?.orientation.name ?? '-'}',
            ),
          ),
          FilledButton.tonal(
            onPressed: () {
              setState(() {
              _saveSet();
              _squatMode = !_squatMode;
              _session = CoachSession(_session.exercise);
            });
              // Confirms that speech works while the coach runs.
              if (_squatMode && _voiceOn) unawaited(_voice.say('ابدأ'));
            },
            child: Text(_squatMode ? 'Stop coach' : 'Start coach'),
          ),
          if (_squatMode)
            TextButton(
              onPressed: () => setState(() {
                _saveSet();
                _session = CoachSession(nextExercise(_session.exercise));
              }),
              child: Text('Exercise: ${_session.exercise.name}'),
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
              _saveSet();
              _mediaPipe = !_mediaPipe;
              unawaited(_open());
            },
            child: const Text('Switch engine'),
          ),
          FilledButton(
            onPressed: () {
              _saveSet();
              _front = !_front;
              unawaited(_open());
            },
            child: const Text('Switch camera'),
          ),
          const SizedBox(height: 16),
          ],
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
