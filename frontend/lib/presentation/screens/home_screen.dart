import 'package:flutter/material.dart';
import 'camera_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recuerdos Ocultos'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icono principal
            Icon(
              Icons.photo_camera_outlined,
              size: 80,
              color: Colors.deepPurple.shade300,
            ),
            const SizedBox(height: 32),
            
            // Título
            const Text(
              'Guardas recuerdos en objetos',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            
            // Descripción
            const Text(
              'Escanea un objeto, guarda un sentimiento.\nVuelve a escanearlo y revívelo.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            
            // Botón principal
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                
                onPressed: () {
                  Navigator.push(
                   context,
                   MaterialPageRoute(builder: (context) => const CameraScreen()),
                  );  
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Text(
                  'ESCANEAR OBJETO',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}