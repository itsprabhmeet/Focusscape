import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'features/ambient/providers/ambient_provider.dart';
import 'features/pomodoro/providers/timer_provider.dart';
import 'features/beatmaker/providers/sequencer_provider.dart';
import 'features/home/home_screen.dart';
import 'data/database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database only on native platforms (web safely returns null)
  if (!kIsWeb) {
    await DatabaseHelper().database;
  }

  // Set system chrome for immersive dark UI
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppTheme.bgVoid,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const FocusScapeApp());
}

class FocusScapeApp extends StatelessWidget {
  const FocusScapeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AmbientProvider()),
        ChangeNotifierProvider(create: (_) => TimerProvider()),
        ChangeNotifierProvider(create: (_) => SequencerProvider()),
      ],
      child: MaterialApp(
        title: 'FocusScape',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
