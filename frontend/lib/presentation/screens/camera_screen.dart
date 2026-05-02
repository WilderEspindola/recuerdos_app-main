import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'capture_emotional_screen.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isReady = false;

  // Lista para guardar las fotos capturadas
  List<File> _capturedPhotos = [];
  int _currentPhotoIndex = 0; // 0: frente, 1: izquierda, 2: derecha
  bool _isCapturing = false;

  // Mensajes guía
  final List<String> _guideMessages = [
    '📷 FOTO 1/3: Enfoca el FRENTE del objeto',
    '📷 FOTO 2/3: Enfoca el LADO IZQUIERDO del objeto',
    '📷 FOTO 3/3: Enfoca el LADO DERECHO del objeto',
  ];

  final List<IconData> _guideIcons = [
    Icons.crop_original,
    Icons.rotate_left,
    Icons.rotate_right,
  ];

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();

      if (_cameras == null || _cameras!.isEmpty) {
        print('No se encontraron cámaras');
        return;
      }

      final camera = _cameras!.first;

      _controller = CameraController(camera, ResolutionPreset.medium);

      await _controller!.initialize();

      if (!mounted) return;

      setState(() {
        _isReady = true;
      });
    } catch (e) {
      print('Error al inicializar cámara: $e');
    }
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_isReady || _isCapturing) return;
    if (_currentPhotoIndex >= 3) return;

    setState(() {
      _isCapturing = true;
    });

    try {
      // Tomar la foto
      final XFile picture = await _controller!.takePicture();
      final File imageFile = File(picture.path);

      // Guardar en la lista
      setState(() {
        _capturedPhotos.add(imageFile);
      });

      // Feedback de éxito
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ ${_guideMessages[_currentPhotoIndex]}'),
            duration: const Duration(seconds: 1),
            backgroundColor: Colors.green,
          ),
        );
      }

      // Pequeña vibración (si el dispositivo lo permite)
      await Future.delayed(const Duration(milliseconds: 100));

      // Pasar a la siguiente foto
      if (_currentPhotoIndex < 2) {
        setState(() {
          _currentPhotoIndex++;
        });
      } else {
        // Ya tenemos las 3 fotos, ir a la pantalla de guardar recuerdo
        _goToCaptureEmotional();
      }
    } catch (e) {
      print('Error al tomar foto: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Error al tomar la foto. Intenta de nuevo.'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isCapturing = false;
      });
    }
  }

  void _goToCaptureEmotional() {
  final String objectId = DateTime.now().millisecondsSinceEpoch.toString();
  
  Navigator.pushReplacementNamed(
    context,
    '/capture',
    arguments: {
      'objectPhotos': _capturedPhotos,
      'objectId': objectId,
    },
  );
}

  void _cancelCapture() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cancelar escaneo?'),
        content: const Text('Perderás el progreso de las fotos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Seguir'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // cerrar diálogo
              Navigator.pop(context); // volver al home
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanea tu objeto'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _cancelCapture,
        ),
      ),
      body: Column(
        children: [
          // Indicadores de progreso (3 círculos)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            color: Colors.deepPurple.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: index < _currentPhotoIndex
                              ? Colors.green
                              : (index == _currentPhotoIndex
                                    ? Colors.deepPurple
                                    : Colors.grey.shade300),
                          border: Border.all(
                            color: index == _currentPhotoIndex
                                ? Colors.deepPurple
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: index < _currentPhotoIndex
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 20,
                                )
                              : (index == _currentPhotoIndex
                                    ? Icon(
                                        _guideIcons[index],
                                        color: Colors.white,
                                        size: 20,
                                      )
                                    : Text(
                                        '${index + 1}',
                                        style: TextStyle(
                                          color: Colors.grey.shade500,
                                        ),
                                      )),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ['Frente', 'Izq', 'Der'][index],
                        style: TextStyle(
                          fontSize: 10,
                          color: index == _currentPhotoIndex
                              ? Colors.deepPurple
                              : Colors.grey,
                          fontWeight: index == _currentPhotoIndex
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),

          // Mensaje guía
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.deepPurple.shade100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_guideIcons[_currentPhotoIndex], color: Colors.deepPurple),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _guideMessages[_currentPhotoIndex],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),

          // Vista de cámara
          Expanded(
            child: _isReady && _controller != null
                ? CameraPreview(_controller!)
                : const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Iniciando cámara...'),
                      ],
                    ),
                  ),
          ),

          // Botón para capturar
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.black.withOpacity(0.8)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed:
                      (_isReady && !_isCapturing && _currentPhotoIndex < 3)
                      ? _takePicture
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(20),
                  ),
                  child: _isCapturing
                      ? const SizedBox(
                          width: 30,
                          height: 30,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.camera_alt, size: 40),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
