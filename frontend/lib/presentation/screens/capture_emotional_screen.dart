import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

// Definir el enum FUERA de la clase para que sea accesible globalmente
enum MemoryType { video, text, photo }

class CaptureEmotionalScreen extends StatefulWidget {
  final List<File> objectPhotos; // Las 3 fotos del objeto
  final String objectId; // ID único para este objeto

  const CaptureEmotionalScreen({
    super.key,
    required this.objectPhotos,
    required this.objectId,
  });

  @override
  State<CaptureEmotionalScreen> createState() => _CaptureEmotionalScreenState();
}

class _CaptureEmotionalScreenState extends State<CaptureEmotionalScreen> {
  MemoryType? _selectedType;

  // Video
  File? _videoFile;
  bool _isRecording = false;

  // Texto
  final TextEditingController _textController = TextEditingController();

  // Foto emocional
  File? _emotionalPhoto;
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guardar este momento'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            _confirmCancel();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mensaje mágico
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple.shade50, Colors.purple.shade50],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.deepPurple.shade400),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Esto quedará oculto en el objeto. Solo tú podrás verlo cuando lo vuelvas a escanear.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.deepPurple.shade700,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              '¿Cómo quieres guardar este momento?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 24),

            // 3 opciones (video, texto, foto)
            Row(
              children: [
                _buildOptionCard(
                  icon: Icons.videocam,
                  label: 'Video',
                  color: Colors.blue,
                  type: MemoryType.video,
                ),
                const SizedBox(width: 16),
                _buildOptionCard(
                  icon: Icons.edit_note,
                  label: 'Texto',
                  color: Colors.green,
                  type: MemoryType.text,
                ),
                const SizedBox(width: 16),
                _buildOptionCard(
                  icon: Icons.photo_camera,
                  label: 'Foto',
                  color: Colors.orange,
                  type: MemoryType.photo,
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Contenido según la opción seleccionada
            if (_selectedType == MemoryType.video) _buildVideoSection(),
            if (_selectedType == MemoryType.text) _buildTextSection(),
            if (_selectedType == MemoryType.photo) _buildPhotoSection(),

            const SizedBox(height: 32),

            // Botón guardar
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _canSave() ? _saveMemory : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Text(
                  'GUARDAR RECUERDO',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required IconData icon,
    required String label,
    required Color color,
    required MemoryType type,
  }) {
    final isSelected = _selectedType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedType = type;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 40, color: isSelected ? color : Colors.grey),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? color : Colors.grey,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          if (_videoFile != null) ...[
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.play_circle_filled,
                      size: 50,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Video grabado',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _videoFile = null;
                    });
                  },
                  icon: const Icon(Icons.delete),
                  label: const Text('Eliminar'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                ),
              ],
            ),
          ] else ...[
            const Icon(Icons.videocam, size: 48, color: Colors.blue),
            const SizedBox(height: 12),
            const Text(
              'Graba un video hablando de lo que sientes ahora',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isRecording ? null : _recordVideo,
              icon: _isRecording
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.fiber_manual_record),
              label: Text(_isRecording ? 'Grabando...' : 'Grabar video'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTextSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.edit, size: 48, color: Colors.green),
          const SizedBox(height: 12),
          const Text(
            'Escribe lo que sientes en este momento',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _textController,
            maxLines: 5,
            onChanged: (value) {
              // Cada vez que el texto cambia, actualizar la UI
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: 'Ej: "Hoy me siento feliz porque..."',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          if (_emotionalPhoto != null) ...[
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: FileImage(_emotionalPhoto!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _emotionalPhoto = null;
                });
              },
              icon: const Icon(Icons.delete),
              label: const Text('Eliminar'),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
            ),
          ] else ...[
            const Icon(Icons.photo_camera, size: 48, color: Colors.orange),
            const SizedBox(height: 12),
            const Text(
              'Toma una foto de cómo te sientes ahora',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _takeEmotionalPhoto,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Tomar foto'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _recordVideo() async {
    setState(() {
      _isRecording = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isRecording = false;
      _videoFile = File('simulated_video.mp4');
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎥 Video grabado (simulación)'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> _takeEmotionalPhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);

      if (photo != null) {
        setState(() {
          _emotionalPhoto = File(photo.path);
        });
      }
    } catch (e) {
      print('Error al tomar foto: $e');
    }
  }

  bool _canSave() {
    if (_selectedType == null) return false;

    switch (_selectedType!) {
      case MemoryType.video:
        return _videoFile != null;
      case MemoryType.text:
        return _textController.text.trim().isNotEmpty;
      case MemoryType.photo:
        return _emotionalPhoto != null;
    }
  }

  void _saveMemory() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('✨ ¡Recuerdo guardado!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock, size: 48, color: Colors.deepPurple),
            const SizedBox(height: 16),
            Text(
              'Tu recuerdo quedó oculto en el objeto.\nVuelve a escanearlo cuando quieras revivirlo.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _selectedType == MemoryType.video
                    ? '🎥 Video guardado'
                    : (_selectedType == MemoryType.text
                          ? '✍️ Texto guardado'
                          : '📸 Foto guardada'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Cerrar el diálogo
              Navigator.pop(context);

              // Volver a HomeScreen de forma limpia
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
            child: const Text('Volver al inicio'),
          ),
        ],
      ),
    );
  }

  void _confirmCancel() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Descartar recuerdo?'),
        content: const Text(
          'Si sales, perderás las fotos del objeto y no guardarás el recuerdo.',
        ),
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
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}
