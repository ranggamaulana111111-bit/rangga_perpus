import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'database/db_init.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/ambient_background.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  initDatabasePlatform();
  runApp(const LibraryApp());
}

class LibraryApp extends StatelessWidget {
  const LibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Perpustakaan Digital',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const SplashScreen(),
      builder: (context, child) {
        return Stack(
          children: [
            const Positioned.fill(
              child: RepaintBoundary(
                child: AmbientBackground(),
              ),
            ),
            child!,
          ],
        );
      },
    );
  }
}
