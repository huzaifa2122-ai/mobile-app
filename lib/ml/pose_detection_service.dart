import 'dart:typed_data';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart'
    as mlkit;
import 'package:google_mlkit_commons/google_mlkit_commons.dart';

import '../models/pose.dart' as app_models;
import '../models/keypoint.dart';
import '../models/pose_validation.dart';
import '../models/joint_angle.dart';
import '../utils/angle_calculator.dart';

/// PoseDetectionService encapsulates Google ML Kit Pose Detection
/// for single-pose inference on both static images and live camera frames.
class PoseDetectionService {
  final mlkit.PoseDetector _poseDetector;

  PoseDetectionService()
    : _poseDetector = mlkit.PoseDetector(
        options: mlkit.PoseDetectorOptions(
          model: mlkit.PoseDetectionModel.accurate,
        ),
      ) {
    _isInitialized = true;
  }

  bool _isInitialized = false;

  /// Ensures the pose detector is ready to receive requests.
  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;
  }

  bool get isInitialized => _isInitialized;

  /// Estimates pose from image bytes (JPEG/PNG format)
  Future<app_models.Pose> estimatePoseFromBytes(Uint8List imageBytes) async {
    await initialize();

    // For static images, save to temporary file and use fromFilePath
    // This is the most reliable way with ML Kit
    final tempDir = await getTemporaryDirectory();
    final tempFile = File(
      '${tempDir.path}/temp_pose_image_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await tempFile.writeAsBytes(imageBytes);

    final inputImage = InputImage.fromFilePath(tempFile.path);
    final poses = await _poseDetector.processImage(inputImage);

    // Clean up temp file
    try {
      await tempFile.delete();
    } catch (_) {
      // Ignore deletion errors
    }

    if (poses.isEmpty) {
      return const app_models.Pose(keypoints: []);
    }

    // Use the first detected pose
    final detectedPose = poses.first;
    return mapMlKitPoseToPose(detectedPose);
  }

  /// Estimates pose from asset path
  Future<app_models.Pose> estimatePoseFromAsset(String assetPath) async {
    await initialize();
    final bytes = await _loadAssetBytes(assetPath);
    return estimatePoseFromBytes(bytes);
  }

  /// Loads asset bytes
  Future<Uint8List> _loadAssetBytes(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    return data.buffer.asUint8List();
  }

  /// Estimates pose from camera image
  Future<app_models.Pose> estimatePoseFromCameraImage(
    CameraImage cameraImage,
  ) async {
    await initialize();

    final inputImage = _cameraImageToInputImage(cameraImage);
    final poses = await _poseDetector.processImage(inputImage);

    if (poses.isEmpty) {
      return const app_models.Pose(keypoints: []);
    }

    // Use the first detected pose
    final detectedPose = poses.first;
    return mapMlKitPoseToPose(detectedPose);
  }

  /// Converts CameraImage to InputImage for ML Kit
  InputImage _cameraImageToInputImage(CameraImage cameraImage) {
    // Concatenate YUV420 planes
    final allBytes = BytesBuilder();
    for (final plane in cameraImage.planes) {
      allBytes.add(plane.bytes);
    }

    return InputImage.fromBytes(
      bytes: allBytes.takeBytes(),
      metadata: InputImageMetadata(
        size: ui.Size(
          cameraImage.width.toDouble(),
          cameraImage.height.toDouble(),
        ),
        rotation: InputImageRotation.rotation0deg,
        format: InputImageFormat.nv21,
        bytesPerRow: cameraImage.planes[0].bytesPerRow,
      ),
    );
  }

  /// Get the pose detector instance
  mlkit.PoseDetector get poseDetector => _poseDetector;

  /// Maps ML Kit Pose to our internal Pose model
  /// ML Kit uses 33 landmarks - we map all of them
  app_models.Pose mapMlKitPoseToPose(mlkit.Pose mlKitPose) {
    final keypoints = <Keypoint>[];

    // All 33 ML Kit landmarks in order
    // https://developers.google.com/ml-kit/vision/pose-detection
    final allLandmarks = [
      mlkit.PoseLandmarkType.nose,
      mlkit.PoseLandmarkType.leftEyeInner,
      mlkit.PoseLandmarkType.leftEye,
      mlkit.PoseLandmarkType.leftEyeOuter,
      mlkit.PoseLandmarkType.rightEyeInner,
      mlkit.PoseLandmarkType.rightEye,
      mlkit.PoseLandmarkType.rightEyeOuter,
      mlkit.PoseLandmarkType.leftEar,
      mlkit.PoseLandmarkType.rightEar,
      mlkit.PoseLandmarkType.leftShoulder,
      mlkit.PoseLandmarkType.rightShoulder,
      mlkit.PoseLandmarkType.leftElbow,
      mlkit.PoseLandmarkType.rightElbow,
      mlkit.PoseLandmarkType.leftWrist,
      mlkit.PoseLandmarkType.rightWrist,
      mlkit.PoseLandmarkType.leftPinky,
      mlkit.PoseLandmarkType.rightPinky,
      mlkit.PoseLandmarkType.leftIndex,
      mlkit.PoseLandmarkType.rightIndex,
      mlkit.PoseLandmarkType.leftThumb,
      mlkit.PoseLandmarkType.rightThumb,
      mlkit.PoseLandmarkType.leftHip,
      mlkit.PoseLandmarkType.rightHip,
      mlkit.PoseLandmarkType.leftKnee,
      mlkit.PoseLandmarkType.rightKnee,
      mlkit.PoseLandmarkType.leftAnkle,
      mlkit.PoseLandmarkType.rightAnkle,
      mlkit.PoseLandmarkType.leftHeel,
      mlkit.PoseLandmarkType.rightHeel,
      mlkit.PoseLandmarkType.leftFootIndex,
      mlkit.PoseLandmarkType.rightFootIndex,
    ];

    // Map all landmarks (31 total, not 33 - ML Kit doesn't have mouthLeft/mouthRight)
    for (final landmarkType in allLandmarks) {
      final landmark = mlKitPose.landmarks[landmarkType];
      if (landmark != null) {
        keypoints.add(
          Keypoint(x: landmark.x, y: landmark.y, score: landmark.likelihood),
        );
      } else {
        // Add empty keypoint if landmark not found
        keypoints.add(const Keypoint(x: 0, y: 0, score: 0));
      }
    }

    return app_models.Pose(keypoints: keypoints);
  }

  /// Validate a mapped pose to decide whether a person / full pose is detected.
  ///
  /// Heuristics used:
  /// - Count landmarks with confidence >= 0.3
  /// - Required key joints must be present (shoulders, hips, knees, ankles)
  /// - If many landmarks missing -> notDetected
  /// - If some key joints missing -> partial
  /// - Otherwise -> detected
  PoseValidationResult validatePose(
    app_models.Pose pose, {
    double confidenceThreshold = 0.3,
  }) {
    final keypoints = pose.keypoints;
    if (keypoints.isEmpty) {
      return const PoseValidationResult(
        state: PoseDetectionState.notDetected,
        averageConfidence: 0,
        detectedLandmarks: 0,
        missingLandmarkIndices: [],
      );
    }

    // ML Kit mapping order (see mapMlKitPoseToPose)
    // Indices for key joints we consider important
    final requiredIndices = <int>[
      9, // leftShoulder
      10, // rightShoulder
      21, // leftHip
      22, // rightHip
      23, // leftKnee
      24, // rightKnee
      25, // leftAnkle
      26, // rightAnkle
    ];

    int detected = 0;
    double sumConf = 0;
    final missing = <int>[];

    for (var i = 0; i < keypoints.length; i++) {
      final kp = keypoints[i];
      sumConf += kp.score;
      if (kp.score >= confidenceThreshold) detected++;
    }

    for (final idx in requiredIndices) {
      if (idx < 0 || idx >= keypoints.length) {
        missing.add(idx);
        continue;
      }
      if (keypoints[idx].score < confidenceThreshold) missing.add(idx);
    }

    final avgConf = keypoints.isNotEmpty ? sumConf / keypoints.length : 0.0;

    // Decide state
    final detectedRatio = keypoints.isNotEmpty
        ? detected / keypoints.length
        : 0.0;

    PoseDetectionState state;
    if (detected < 6 || detectedRatio < 0.25 || avgConf < 0.15) {
      state = PoseDetectionState.notDetected;
    } else if (missing.isNotEmpty || detectedRatio < 0.6 || avgConf < 0.4) {
      state = PoseDetectionState.partial;
    } else {
      state = PoseDetectionState.detected;
    }

    return PoseValidationResult(
      state: state,
      averageConfidence: avgConf,
      detectedLandmarks: detected,
      missingLandmarkIndices: missing,
    );
  }

  /// Calculate all key joint angles from a mapped pose.
  /// Returns PoseAngles containing elbow, knee, hip, shoulder, and spine angles.
  PoseAngles calculateAngles(app_models.Pose pose) {
    return AngleCalculator.calculatePoseAngles(pose.keypoints);
  }

  void dispose() {
    _poseDetector.close();
    _isInitialized = false;
  }
}
