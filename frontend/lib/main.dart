import 'package:flutter/material.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/camera_screen.dart';
import 'presentation/screens/capture_emotional_screen.dart';

void main() {
  runApp(const RecuerdosApp());
}

class RecuerdosApp extends StatelessWidget {
  const RecuerdosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recuerdos Ocultos',
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/camera': (context) => const CameraScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/capture') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (context) => CaptureEmotionalScreen(
              objectPhotos: args['objectPhotos'],
              objectId: args['objectId'],
            ),
          );
        }
        return null;
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}