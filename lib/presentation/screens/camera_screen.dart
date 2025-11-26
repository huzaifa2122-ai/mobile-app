import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/posture_entity.dart';
import '../../ml/movenet_service.dart';
import '../../utils/posture_classifier.dart';
import '../painter/posture_painter.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  late MoveNetService _moveNetService;
  bool _isInitialized = false;
  bool _isProcessingFrame = false;
  bool _isPaused = false;

  List<KeypointEntity>? _liveKeypoints;
  String _liveClassification = 'unknown';
  double _liveConfidence = 0;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _moveNetService = context.read<MoveNetService>();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No cameras available'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      _controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _controller!.initialize();
      await _controller!.startImageStream(_processCameraImage);

      if (!mounted) return;
      setState(() {
        _isInitialized = true;
      });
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

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isProcessingFrame || _isPaused) {
      return;
    }
    _isProcessingFrame = true;

    try {
      final keypoints = await _moveNetService.estimatePoseFromCameraImage(image);
      if (!mounted) return;

      setState(() {
        _liveKeypoints = keypoints;
        _liveClassification = PostureClassifier.classify(keypoints);
        _liveConfidence = PostureClassifier.averageConfidence(keypoints);
      });
    } catch (e) {
      if (mounted) {
        debugPrint('MoveNet camera error: $e');
      }
    } finally {
      _isProcessingFrame = false;
    }
  }

  @override
  void dispose() {
    _controller?.stopImageStream();
    _controller?.dispose();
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

          if (_liveKeypoints != null)
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final previewSize = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  return CustomPaint(
                    painter: PosturePainter(
                      keypoints: _liveKeypoints!,
                      imageSize: previewSize,
                    ),
                  );
                },
              ),
            ),

          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isPaused ? Colors.grey : Colors.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isPaused ? 'Paused' : 'Analyzing...',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_liveKeypoints != null)
            Positioned(
              bottom: 32,
              left: 16,
              right: 16,
              child: Card(
                color: _getPostureColor(_liveClassification).withValues(alpha: 0.9),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _getPostureIcon(_liveClassification),
                            color: Colors.white,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _getPostureTitle(_liveClassification),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: _liveConfidence.clamp(0, 1),
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Confidence: ${(_liveConfidence * 100).toStringAsFixed(1)}%',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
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
      default:
        return 'Unknown Posture';
    }
  }
}

