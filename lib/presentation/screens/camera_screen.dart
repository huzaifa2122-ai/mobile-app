import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart'
    as mlkit;

import '../../ml/pose_detection_service.dart';
import '../../ml/exercise_recognizer.dart';
import '../../models/pose.dart' as app_models;
import '../../models/pose_validation.dart';
import '../../models/joint_angle.dart';
import '../../models/exercise.dart';
import '../../utils/posture_classifier.dart';
import '../../widgets/pose_painter.dart';
import '../../domain/entities/posture_entity.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  late PoseDetectionService _poseDetectionService;
  late ExerciseRecognizer _exerciseRecognizer;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;
  bool _isInitialized = false;
  bool _isProcessingFrame = false;
  bool _isPaused = false;
  bool _isRecording = false;
  String _selectedClass = _poseClasses.first;

  static const List<String> _poseClasses = [
    'straight',
    'slouch',
    'pushup',
    'squat',
    'plank',
    'yoga_warrior',
    'yoga_tree',
    'custom_x',
  ];

  List<KeypointEntity>? _liveKeypoints;
  List<mlkit.Pose> _poses = [];
  InputImageRotation _rotation = InputImageRotation.rotation0deg;
  String _liveClassification = 'unknown';
  double _liveConfidence = 0;
  PoseValidationResult? _poseValidationResult;
  PoseAngles? _poseAngles;
  ExerciseState? _exerciseState;
  double _fps = 0;
  DateTime? _lastProcessedTime;
  DateTime? _lastInferenceTime;
  static const Duration _minInferenceInterval = Duration(milliseconds: 60);

  @override
  void initState() {
    super.initState();
    _exerciseRecognizer = ExerciseRecognizer();
    _initializeCamera();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _poseDetectionService = context.read<PoseDetectionService>();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No cameras available'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Start with back camera if available, otherwise use front camera
      _selectedCameraIndex =
          _cameras.indexWhere(
                (camera) => camera.lensDirection == CameraLensDirection.back,
              ) >=
              0
          ? _cameras.indexWhere(
              (camera) => camera.lensDirection == CameraLensDirection.back,
            )
          : 0;

      await _initializeCameraController();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error initializing camera: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _initializeCameraController() async {
    if (_cameras.isEmpty) return;

    final camera = _cameras[_selectedCameraIndex];

    // Dispose previous controller if exists
    await _controller?.dispose();

    _controller = CameraController(
      camera,
      ResolutionPreset.high, // Optimized for better quality
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    await _controller!.initialize();

    // Optimize camera settings for better quality
    try {
      // Set exposure mode to auto
      await _controller!.setExposureMode(ExposureMode.auto);
      // Set focus mode to auto with continuous focusing
      await _controller!.setFocusMode(FocusMode.auto);
      // Enable flash if available
      await _controller!.setFlashMode(FlashMode.auto);
    } catch (e) {
      debugPrint('Could not set camera options: $e');
    }

    await _controller!.startImageStream(_processCameraImage);

    if (!mounted) return;
    setState(() {
      _isInitialized = true;
    });
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Only one camera available'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isInitialized = false;
    });

    // Stop current stream
    await _controller?.stopImageStream();
    await _controller?.dispose();

    // Switch to the other camera
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;

    await _initializeCameraController();
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isProcessingFrame || _isPaused) return;

    final now = DateTime.now();
    if (_lastInferenceTime != null &&
        now.difference(_lastInferenceTime!) < _minInferenceInterval) {
      return;
    }
    _lastInferenceTime = now;
    _isProcessingFrame = true;

    try {
      // Update rotation based on camera sensor
      _rotation = _getRotation();

      // Process image with ML Kit directly
      final inputImage = _inputImageFromCameraImage(image);
      final poses = await _poseDetectionService.poseDetector.processImage(
        inputImage,
      );

      if (!mounted) return;

      // Convert to our internal format for classification
      final appPose = poses.isNotEmpty
          ? _poseDetectionService.mapMlKitPoseToPose(poses.first)
          : null;

      final keypoints = appPose != null ? _poseToEntities(appPose) : null;

      // Validate pose (detected / partial / not detected)
      if (appPose != null) {
        _poseValidationResult = _poseDetectionService.validatePose(appPose);
        // Calculate joint angles
        _poseAngles = _poseDetectionService.calculateAngles(appPose);

        // Recognize exercise and count reps
        final detectedExercise = _exerciseRecognizer.detectExercise(
          _poseAngles!,
        );
        _exerciseState = _exerciseRecognizer.processFrame(
          _poseAngles!,
          detectedExercise,
        );
      } else {
        _poseValidationResult = null;
        _poseAngles = null;
        _exerciseState = null;
      }

      setState(() {
        _poses = poses;
        _liveKeypoints = keypoints;
        if (keypoints != null) {
          _liveClassification = PostureClassifier.classify(keypoints);
          _liveConfidence = PostureClassifier.averageConfidence(keypoints);
        }

        if (_lastProcessedTime != null) {
          final delta = now.difference(_lastProcessedTime!).inMilliseconds;
          if (delta > 0) {
            _fps = 1000 / delta;
          }
        }
        _lastProcessedTime = now;
      });
    } catch (e) {
      debugPrint('Pose detection error: $e');
    } finally {
      _isProcessingFrame = false;
    }
  }

  @override
  void dispose() {
    _controller?.stopImageStream();
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Pose Detection'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _switchCamera,
            icon: const Icon(Icons.cameraswitch),
            tooltip: 'Switch camera',
          ),
          IconButton(
            onPressed: () async {
              if (_controller == null) return;
              setState(() {
                _isPaused = !_isPaused;
              });
            },
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
            tooltip: _isPaused ? 'Resume analysis' : 'Pause analysis',
          ),
        ],
      ),
      body: Stack(
        children: [
          if (_isInitialized && _controller != null)
            Positioned.fill(child: CameraPreview(_controller!))
          else
            const Center(child: CircularProgressIndicator()),

          if (_isInitialized && _controller != null)
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      // Camera preview
                      Positioned.fill(child: CameraPreview(_controller!)),
                      // Skeleton overlay
                      if (_poses.isNotEmpty)
                        Positioned.fill(
                          child: CustomPaint(
                            painter: PosePainter(
                              _poses,
                              Size(
                                _controller!.value.previewSize!.height,
                                _controller!.value.previewSize!.width,
                              ),
                              _rotation,
                              _cameras[_selectedCameraIndex].lensDirection,
                              _selectedClass,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),

          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildAnalyzerChip(
                        icon: _isPaused
                            ? Icons.pause_circle_filled
                            : Icons.bolt,
                        label: _isPaused ? 'Paused' : 'Analyzing',
                        color: _isPaused ? Colors.grey : Colors.greenAccent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    _buildAnalyzerChip(
                      icon: Icons.speed,
                      label: '${_fps.toStringAsFixed(1)} FPS',
                      color: Colors.lightBlueAccent,
                    ),
                    const SizedBox(width: 10),
                    _buildPoseStatusChip(),
                    if (_exerciseState != null &&
                        _exerciseState!.exerciseType !=
                            ExerciseType.unknown) ...[
                      const SizedBox(width: 10),
                      _buildExerciseChip(),
                    ],
                  ],
                ),
                if (_liveKeypoints != null) ...[
                  const SizedBox(height: 8),
                  _buildAnalyzerChip(
                    icon: Icons.accessibility_new,
                    label:
                        '${_liveKeypoints!.where((kp) => kp.confidence >= 0.3).length}/31 Landmarks',
                    color: Colors.orangeAccent,
                  ),
                ],
              ],
            ),
          ),

          Positioned(
            bottom: 24,
            left: 16,
            right: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildClassSelector(),
                const SizedBox(height: 12),
                _buildStatusCard(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPoseStatusChip() {
    final result = _poseValidationResult;
    String label = 'Pose: Unknown';
    Color color = Colors.grey;

    if (result == null) {
      label = 'Pose not detected';
      color = Colors.redAccent;
    } else {
      switch (result.state) {
        case PoseDetectionState.detected:
          label = 'Pose detected';
          color = Colors.greenAccent;
          break;
        case PoseDetectionState.partial:
          label = 'Partial pose';
          color = Colors.orangeAccent;
          break;
        case PoseDetectionState.notDetected:
          label = 'Pose not detected';
          color = Colors.redAccent;
          break;
      }
    }

    return _buildAnalyzerChip(icon: Icons.person, label: label, color: color);
  }

  Widget _buildExerciseChip() {
    final state = _exerciseState;
    if (state == null) return const SizedBox.shrink();

    return _buildAnalyzerChip(
      icon: Icons.fitness_center,
      label: '${state.exerciseType.displayName}: ${state.repCount}',
      color: Colors.purpleAccent,
    );
  }

  IconData _getPostureIcon(String classification) {
    switch (classification.toLowerCase()) {
      case 'good':
        return Icons.check_circle;
      case 'forward_head':
        return Icons.arrow_forward;
      case 'rounded_shoulders':
        return Icons.arrow_downward;
      case 'slouching':
        return Icons.arrow_downward;
      default:
        return Icons.help_outline;
    }
  }

  Color _getPostureColor(String classification) {
    switch (classification.toLowerCase()) {
      case 'good':
        return Colors.green;
      case 'forward_head':
      case 'rounded_shoulders':
      case 'slouching':
        return Colors.orange;
      case 'no_person':
        return Colors.blueGrey;
      default:
        return Colors.grey;
    }
  }

  String _getPostureTitle(String classification) {
    switch (classification.toLowerCase()) {
      case 'good':
        return 'Good Posture ✓';
      case 'forward_head':
        return 'Forward Head Posture';
      case 'rounded_shoulders':
        return 'Rounded Shoulders';
      case 'slouching':
        return 'Slouching Detected';
      case 'no_person':
        return 'No person detected';
      default:
        return 'Unknown Posture';
    }
  }

  Widget _buildAnalyzerChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    final color = _getPostureColor(_liveClassification).withValues(alpha: 0.9);
    final icon = _getPostureIcon(_liveClassification);
    final title = _getPostureTitle(_liveClassification);
    final advice = _getAdvice(_liveClassification);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      advice,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: LinearProgressIndicator(
                    value: _liveConfidence.clamp(0, 1),
                    minHeight: 10,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${(_liveConfidence * 100).toStringAsFixed(1)}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (_poseAngles != null) ...[
            const SizedBox(height: 12),
            _buildAnglesPanel(),
          ],
          if (_exerciseState != null &&
              _exerciseState!.exerciseType != ExerciseType.unknown) ...[
            const SizedBox(height: 12),
            _buildExercisePanel(),
          ],
        ],
      ),
    );
  }

  Widget _buildAnglesPanel() {
    final angles = _poseAngles;
    if (angles == null) return const SizedBox.shrink();

    final validAngles = angles.getValidAngles();
    if (validAngles.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Joint Angles',
            style: TextStyle(
              color: Colors.cyanAccent,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: validAngles.map((angle) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.cyan.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.cyanAccent.withValues(alpha: 0.5),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  '${angle.jointName}: ${angle.angle.toStringAsFixed(0)}°',
                  style: const TextStyle(
                    color: Colors.cyanAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildExercisePanel() {
    final state = _exerciseState;
    if (state == null || state.exerciseType == ExerciseType.unknown) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.purple.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                state.exerciseType.displayName,
                style: const TextStyle(
                  color: Colors.purpleAccent,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.purpleAccent.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.purpleAccent),
                ),
                child: Text(
                  'Reps: ${state.repCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (state.currentPhaseProgress != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: state.currentPhaseProgress!.clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: Colors.purple.withValues(alpha: 0.3),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Colors.purpleAccent,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildClassSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedClass,
                dropdownColor: Colors.black87,
                iconEnabledColor: Colors.white,
                items: _poseClasses
                    .map(
                      (pose) => DropdownMenuItem(
                        value: pose,
                        child: Text(
                          pose,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _selectedClass = value);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Selected class: $value'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: _isRecording ? Colors.redAccent : Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onPressed: _toggleRecording,
            icon: Icon(_isRecording ? Icons.stop : Icons.fiber_manual_record),
            label: Text(_isRecording ? 'Stop' : 'Record'),
          ),
        ],
      ),
    );
  }

  void _toggleRecording() {
    setState(() {
      _isRecording = !_isRecording;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isRecording
              ? 'Recording $_selectedClass samples...'
              : 'Recording stopped. You can switch classes.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _getAdvice(String classification) {
    switch (classification.toLowerCase()) {
      case 'good':
        return 'Nice alignment! Keep your core engaged.';
      case 'forward_head':
        return 'Draw your chin back over your shoulders.';
      case 'rounded_shoulders':
        return 'Open your chest and rotate shoulders back.';
      case 'slouching':
        return 'Lengthen your spine and stack ears over shoulders.';
      case 'no_person':
        return 'Step fully into the frame for accurate tracking.';
      default:
        return 'Adjust your position for a clearer reading.';
    }
  }

  InputImageRotation _getRotation() {
    if (Platform.isAndroid) {
      switch (_controller!.value.deviceOrientation) {
        case DeviceOrientation.portraitUp:
          return InputImageRotation.rotation90deg;
        case DeviceOrientation.portraitDown:
          return InputImageRotation.rotation270deg;
        case DeviceOrientation.landscapeLeft:
          return _cameras[_selectedCameraIndex].lensDirection ==
                  CameraLensDirection.front
              ? InputImageRotation.rotation270deg
              : InputImageRotation.rotation90deg;
        case DeviceOrientation.landscapeRight:
          return _cameras[_selectedCameraIndex].lensDirection ==
                  CameraLensDirection.front
              ? InputImageRotation.rotation90deg
              : InputImageRotation.rotation270deg;
      }
    } else if (Platform.isIOS) {
      switch (_controller!.value.deviceOrientation) {
        case DeviceOrientation.portraitUp:
          return InputImageRotation.rotation90deg;
        case DeviceOrientation.portraitDown:
          return InputImageRotation.rotation270deg;
        case DeviceOrientation.landscapeLeft:
          return InputImageRotation.rotation0deg;
        case DeviceOrientation.landscapeRight:
          return InputImageRotation.rotation180deg;
      }
    }
    return InputImageRotation.rotation0deg;
  }

  InputImage _inputImageFromCameraImage(CameraImage image) {
    final allBytes = _concatenatePlanes(image.planes);
    final width = image.width;
    final height = image.height;

    return InputImage.fromBytes(
      bytes: allBytes,
      metadata: InputImageMetadata(
        size: Size(width.toDouble(), height.toDouble()),
        rotation: _getRotation(),
        format: InputImageFormat.nv21,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final WriteBuffer allBytes = WriteBuffer();
    for (final plane in planes) {
      allBytes.putUint8List(plane.bytes);
    }
    return allBytes.done().buffer.asUint8List();
  }

  List<KeypointEntity> _poseToEntities(app_models.Pose pose) {
    return pose.keypoints
        .asMap()
        .entries
        .map(
          (entry) => KeypointEntity(
            index: entry.key,
            x: entry.value.x,
            y: entry.value.y,
            confidence: entry.value.score,
          ),
        )
        .toList();
  }
}
