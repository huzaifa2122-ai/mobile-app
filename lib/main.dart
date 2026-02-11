import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'core/constants/app_constants.dart';
import 'data/repositories/posture_repository_impl.dart';
import 'data/repositories/user_profile_repository_firebase_impl.dart';
import 'domain/repositories/posture_repository.dart';
import 'domain/repositories/user_profile_repository.dart';
import 'ml/pose_detection_service.dart';
import 'ml/step_counter_service.dart';
import 'presentation/screens/splash_screen.dart';
import 'state/blocs/posture_bloc/posture_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase safely
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') {
      rethrow;
    }
  } catch (e) {
    // Handle other initialization errors
    rethrow;
  }

  final poseDetectionService = PoseDetectionService();
  await poseDetectionService.initialize();

  // Initialize step counter service
  final stepCounterService = StepCounterService();
  try {
    await stepCounterService.initialize();
  } catch (e) {
    debugPrint('Warning: Could not initialize step counter service: $e');
  }

  runApp(
    MyApp(
      poseDetectionService: poseDetectionService,
      stepCounterService: stepCounterService,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    required this.poseDetectionService,
    required this.stepCounterService,
    super.key,
  });

  final PoseDetectionService poseDetectionService;
  final StepCounterService stepCounterService;

  @override
  Widget build(BuildContext context) {
    final PostureRepository repository = PostureRepositoryImpl(
      poseDetectionService: poseDetectionService,
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<PoseDetectionService>.value(
          value: poseDetectionService,
        ),
        RepositoryProvider<StepCounterService>.value(value: stepCounterService),
        RepositoryProvider<PostureRepository>.value(value: repository),
        RepositoryProvider<UserProfileRepository>.value(
          value: UserProfileRepositoryFirebaseImpl(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<PostureBloc>(
            create: (context) =>
                PostureBloc(repository: context.read<PostureRepository>()),
          ),
        ],
        child: MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark().copyWith(
            primaryColor: const Color(0xFF1A1A2E), // Dark navy
            scaffoldBackgroundColor: const Color(0xFF0A0A0A), // Deep black
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF00D4FF), // Electric blue
              secondary: Color(0xFF00FF88), // Neon green
              tertiary: Color(0xFFFF6B35), // Orange
              surface: Color(0xFF1A1A2E),
            ),
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
            cardTheme: CardThemeData(
              elevation: 8,
              shadowColor: Colors.black.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: const Color(0xFF1A1A2E),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00D4FF),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF1A1A2E),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF00D4FF),
                  width: 2,
                ),
              ),
            ),
          ),
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
