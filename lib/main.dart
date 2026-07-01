import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:huex/core/constants/app_constants.dart';
import 'package:huex/core/constants/app_routes.dart';
import 'package:huex/core/theme/app_theme.dart';
import 'package:huex/features/palette/data/models/palette_model.dart';
import 'package:huex/features/palette/data/palette_repository.dart';
import 'package:huex/features/palette/presentation/bloc/palette_bloc.dart';
import 'package:huex/features/palette/presentation/screens/palette_screen.dart';
import 'package:huex/features/picker/data/image_repository.dart';
import 'package:huex/features/picker/presentation/bloc/picker_bloc.dart';
import 'package:huex/features/picker/presentation/screens/picker_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0A0A0F),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  await Hive.initFlutter();
  Hive.registerAdapter(PaletteModelAdapter());
  await Hive.openBox<PaletteModel>(AppConstants.paletteBoxName);

  runApp(const HueXApp());
}

class HueXApp extends StatelessWidget {
  const HueXApp({super.key});

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
        providers: [
          RepositoryProvider(create: (_) => ImageRepository()),
          RepositoryProvider(create: (_) => PaletteRepository()),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => PickerBloc(
                imageRepository: context.read<ImageRepository>(),
              ),
            ),
            BlocProvider(
              create: (context) => PaletteBloc(
                paletteRepository: context.read<PaletteRepository>(),
              ),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: AppConstants.appName,
            theme: AppTheme.darkTheme,
            initialRoute: AppRoutes.home,
            routes: {
              AppRoutes.home: (_) => const PickerScreen(),
              AppRoutes.palette: (_) => const PaletteScreen(), // ✅ FIXED
              // AppRoutes.history: (_) => const HistoryScreen(), // Feature 3
            },
          ),
        ),
      );
}
