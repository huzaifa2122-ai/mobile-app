import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/constants/app_constants.dart';
import 'data/repositories/posture_repository_impl.dart';
import 'domain/repositories/posture_repository.dart';
import 'ml/movenet_service.dart';
import 'presentation/screens/home_screen.dart';
import 'state/blocs/posture_bloc/posture_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final moveNetService = MoveNetService();
  await moveNetService.initialize();
  runApp(MyApp(moveNetService: moveNetService));
}

class MyApp extends StatelessWidget {
  const MyApp({required this.moveNetService, super.key});

  final MoveNetService moveNetService;

  @override
  Widget build(BuildContext context) {
    final PostureRepository repository = PostureRepositoryImpl(
      moveNetService: moveNetService,
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<MoveNetService>.value(value: moveNetService),
        RepositoryProvider<PostureRepository>.value(value: repository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<PostureBloc>(
            create: (context) => PostureBloc(
              repository: context.read<PostureRepository>(),
            ),
          ),
        ],
        child: MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
            useMaterial3: true,
            cardTheme: CardThemeData(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
