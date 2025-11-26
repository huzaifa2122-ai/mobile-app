class AppConstants {
  // App Info
  static const String appName = 'AI Mobile App';
  static const String appVersion = '1.0.0';

  // ML Model Paths
  static const String movenetModelPath = 'assets/models/movenet.tflite';
  static const String postureClassifierModelPath = 'assets/models/posture_classifier.tflite';
  static const int movenetInputSize = 256;
  static const int movenetKeypointCount = 17;
  static const String samplePoseAsset = 'assets/images/sample_pose.png';

  // Image Constants
  static const double defaultImageWidth = 256.0;
  static const double defaultImageHeight = 256.0;

  // API Constants (if needed)
  static const String baseUrl = 'https://api.example.com';
}
