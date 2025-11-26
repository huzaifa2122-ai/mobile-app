# AI Mobile App

A Flutter application with clean architecture for AI/ML posture analysis.

## Project Structure

```
lib/
 ├─ core/
 │   ├─ constants/     # App-wide constants
 │   └─ utils/         # Utility functions
 ├─ data/
 │   ├─ models/        # Data models
 │   ├─ services/      # API and ML services
 │   └─ repositories/  # Repository implementations
 ├─ ml/
 │   └─ movenet_service.dart  # MoveNet pose detection service
 ├─ utils/
 │   ├─ image_utils.dart      # Camera/image preprocessing helpers
 │   └─ posture_classifier.dart
 ├─ domain/
 │   ├─ entities/      # Business entities
 │   └─ repositories/  # Repository interfaces
 ├─ presentation/
 │   ├─ screens/       # UI screens
 │   ├─ widgets/       # Reusable widgets
 │   └─ painter/       # Custom painters
 ├─ state/
 │   └─ blocs/         # State management (BLoC)
 └─ main.dart

assets/
 ├─ models/            # TensorFlow Lite models
 ├─ images/            # Image assets
 └─ icons/             # Icon assets

scripts/
 ├─ dataset_creation/  # Dataset creation scripts
 └─ training/          # Model training scripts
```

## Features

- ✅ Clean Architecture
- ✅ BLoC State Management
- ✅ TensorFlow Lite Integration
- ✅ Posture Analysis
- ✅ Custom Painters for Visualization
- ✅ Diagnostics: model self-test, static image test, live camera landmarks

## Getting Started

1. Install Flutter dependencies:
```bash
flutter pub get
```

2. Download the MoveNet **Thunder** model (256×256 RGB input) from [TensorFlow Hub](https://tfhub.dev/google/lite-model/movenet/singlepose/thunder/3?lite-format=tflite), rename it to `movenet.tflite`, and place it inside `assets/models/`.

3. Replace `assets/images/sample_pose.png` with a real photo of a person for the built-in static image test.

4. (Optional) Add additional TensorFlow Lite models such as `posture_classifier.tflite` to `assets/models/`.

5. Run the app:
```bash
flutter run
```

## Testing

- Run MoveNet service tests (verifies interpreter wiring and tensor parsing):

```bash
flutter test test/movenet_service_test.dart
```

## Dependencies

- `flutter_bloc`: State management
- `tflite_flutter`: TensorFlow Lite integration
- `camera`: Camera functionality
- `image`: Image processing + tensor preparation
- `equatable`: Value equality
- `intl`: Internationalization
- `path_provider`: File system paths
- `shared_preferences`: Local storage

## Architecture

This project follows Clean Architecture principles:

- **Domain Layer**: Business logic and entities (framework-independent)
- **Data Layer**: Data sources, models, and repository implementations
- **Presentation Layer**: UI components, screens, and widgets
- **State Layer**: State management using BLoC pattern

## License

MIT

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
