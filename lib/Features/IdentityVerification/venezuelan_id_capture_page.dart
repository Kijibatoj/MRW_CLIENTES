import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'dart:convert';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/auth_utils.dart';

class VenezuelanIdCapturePage extends StatefulWidget {
  const VenezuelanIdCapturePage({super.key});

  @override
  _VenezuelanIdCapturePageState createState() =>
      _VenezuelanIdCapturePageState();
}

class _VenezuelanIdCapturePageState extends State<VenezuelanIdCapturePage> {
  CameraController? _cameraController;
  bool _isInitialized = false;
  bool _isProcessing = false;
  bool _faceDetected = false;
  bool _venezuelanTextDetected = false;
  bool _captureReady = false;

  // ML Kit detectors
  late FaceDetector _faceDetector;
  late TextRecognizer _textRecognizer;

  @override
  void initState() {
    super.initState();
    _initializeDetectors();
    _initializeCamera();
  }

  void _initializeDetectors() {
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableContours: false,
        enableLandmarks: false,
        enableClassification: false,
        enableTracking: false,
      ),
    );
    _textRecognizer = TextRecognizer();
  }

  Future<void> _initializeCamera() async {
    try {
      // Request camera permission
      final status = await Permission.camera.request();
      if (status != PermissionStatus.granted) {
        _showError('Permiso de cámara requerido');
        return;
      }

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _showError('No se encontró cámara disponible');
        return;
      }

      // Use the highest resolution available
      _cameraController = CameraController(
        cameras[0],
        ResolutionPreset.veryHigh, // Increased resolution
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _startRealTimeDetection();
      }
    } catch (e) {
      print('Error initializing camera: $e');
      _showError('Error al inicializar cámara: $e');
    }
  }

  void _startRealTimeDetection() {
    if (!_isInitialized || _isProcessing) return;

    Future.delayed(const Duration(milliseconds: 2000), () {
      if (_isInitialized && !_isProcessing && mounted) {
        _detectFaceAndText();
        _startRealTimeDetection();
      }
    });
  }

  Future<void> _detectFaceAndText() async {
    if (!_isInitialized ||
        _isProcessing ||
        _cameraController == null ||
        !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      // Take a picture for detection
      final XFile image = await _cameraController!.takePicture();
      final inputImage = InputImage.fromFilePath(image.path);

      // Detect faces
      final faces = await _faceDetector.processImage(inputImage);

      // Recognize text
      final recognizedText = await _textRecognizer.processImage(inputImage);

      // Check for Venezuelan text
      final hasVenezuelanText = _detectVenezuelanText(recognizedText.text);

      if (mounted) {
        setState(() {
          _faceDetected = faces.isNotEmpty;
          _venezuelanTextDetected = hasVenezuelanText;
          _captureReady = _faceDetected && _venezuelanTextDetected;
        });
      }

      // Clean up temporary image
      try {
        await File(image.path).delete();
      } catch (e) {
        print('Error deleting temp file: $e');
      }
    } catch (e) {
      print('Error in detection: $e');
      // Don't show error to user for detection failures
    }
  }

  bool _detectVenezuelanText(String text) {
    final upperText = text.toUpperCase();
    return upperText.contains('VENEZOLANO') ||
        upperText.contains('VENEZUELA') ||
        upperText.contains('REPUBLICA BOLIVARIANA') ||
        upperText.contains('BOLIVARIANA');
  }

  Future<void> _captureAndSave() async {
    if (!_captureReady ||
        _isProcessing ||
        !_cameraController!.value.isInitialized) {
      _showError('Cámara no lista para capturar');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // Capture final image
      final XFile image = await _cameraController!.takePicture();

      // Validate image file exists
      final imageFile = File(image.path);
      if (!await imageFile.exists()) {
        throw Exception('No se pudo crear la imagen');
      }

      // Read image bytes
      final bytes = await imageFile.readAsBytes();

      // Validate image size
      if (bytes.isEmpty) {
        throw Exception('Imagen capturada está vacía');
      }

      // Convert to base64
      final base64Image = base64Encode(bytes);

      // Save to local storage
      await _saveImageToDatabase(base64Image);

      // Clean up temporary file
      try {
        await imageFile.delete();
      } catch (e) {
        print('Error deleting temp file: $e');
      }

      // Show success
      _showSuccessDialog();
    } catch (e) {
      print('Error in capture: $e');
      _showError('Error al capturar imagen: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _saveImageToDatabase(String base64Image) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timestamp = DateTime.now().toIso8601String();

      // Clean old images (keep only last 5)
      await _cleanOldImages(prefs);

      // Save image with timestamp
      await prefs.setString('cedula_image_$timestamp', base64Image);

      // Save metadata
      await prefs.setString(
        'cedula_metadata_$timestamp',
        json.encode({
          'timestamp': timestamp,
          'face_detected': _faceDetected,
          'venezuelan_text_detected': _venezuelanTextDetected,
          'image_size': base64Image.length,
          'resolution': 'veryHigh',
        }),
      );

      print('Image saved successfully to local database');
      print('Image size: ${base64Image.length} characters');
      print('Timestamp: $timestamp');
    } catch (e) {
      print('Error saving to database: $e');
      throw Exception('Error al guardar imagen');
    }
  }

  Future<void> _cleanOldImages(SharedPreferences prefs) async {
    try {
      // Get all keys that start with 'cedula_image_'
      final keys =
          prefs
              .getKeys()
              .where((key) => key.startsWith('cedula_image_'))
              .toList();

      if (keys.length > 5) {
        // Sort keys by timestamp (newest first)
        keys.sort((a, b) {
          final timestampA = a.replaceFirst('cedula_image_', '');
          final timestampB = b.replaceFirst('cedula_image_', '');
          return timestampB.compareTo(timestampA);
        });

        // Remove oldest images (keep only last 5)
        final keysToRemove = keys.skip(5);
        for (final key in keysToRemove) {
          await prefs.remove(key);
          // Also remove corresponding metadata
          final metadataKey = key.replaceFirst(
            'cedula_image_',
            'cedula_metadata_',
          );
          await prefs.remove(metadataKey);
          print('Removed old image: $key');
        }
      }
    } catch (e) {
      print('Error cleaning old images: $e');
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 20),
                Text(
                  'Cédula Capturada',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'La imagen ha sido guardada exitosamente en alta calidad',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Rostro detectado',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.green),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Texto venezolano verificado',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.green),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.high_quality,
                      color: Colors.green,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Calidad muy alta',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.green),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.refresh, color: Colors.blue, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Puedes escanear múltiples cédulas',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.blue),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  // Resetear el estado para permitir otra captura
                  setState(() {
                    _captureReady = false;
                    _faceDetected = false;
                    _venezuelanTextDetected = false;
                  });
                },
                child: const Text('Escanear Otra'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();

                  // MEJORADO: Manejo más robusto del flujo de navegación
                  try {
                    final args =
                        ModalRoute.of(context)?.settings.arguments
                            as Map<String, dynamic>?;
                    print('🔍 _showSuccessDialog: args = $args');

                    // Verificar si viene del registro
                    if (args != null && args['fromRegistration'] == true) {
                      print(
                        '✅ _showSuccessDialog: Viene del registro, continuar con OTP',
                      );
                      // Viene del registro: continuar con verificación OTP
                      Navigator.of(context).pushReplacementNamed(
                        '/otpVerification',
                        arguments: {
                          'email': args['email'] ?? '',
                          'userName': args['userName'] ?? '',
                        },
                      );
                    } else {
                      print(
                        '✅ _showSuccessDialog: No viene del registro, verificar estado del usuario',
                      );
                      // No viene del registro: verificar si el usuario está autenticado
                      final isAuthenticated =
                          await AuthUtils.isUserAuthenticated();
                      final userData = await AuthUtils.getUserData();

                      if (isAuthenticated && userData != null) {
                        // Usuario ya autenticado: ir al home
                        print(
                          '✅ _showSuccessDialog: Usuario autenticado, ir al home',
                        );
                        Navigator.of(context).pushReplacementNamed('/home');
                      } else {
                        // Usuario no autenticado: ir al login para que pueda autenticarse
                        print(
                          '✅ _showSuccessDialog: Usuario no autenticado, ir al login',
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Cédula capturada exitosamente. Ahora puedes iniciar sesión.',
                            ),
                            backgroundColor: Colors.green,
                            duration: Duration(seconds: 3),
                          ),
                        );
                        Navigator.of(context).pushReplacementNamed('/login');
                      }
                    }
                  } catch (e) {
                    print('❌ _showSuccessDialog: Error en navegación: $e');
                    // Fallback seguro: ir al login
                    Navigator.of(context).pushReplacementNamed('/login');
                  }
                },
                child: Text(() {
                  // MEJORADO: Determinar texto del botón dinámicamente
                  final args =
                      ModalRoute.of(context)?.settings.arguments
                          as Map<String, dynamic>?;
                  if (args != null && args['fromRegistration'] == true) {
                    return 'Continuar con Verificación';
                  } else {
                    return 'Continuar';
                  }
                }()),
              ),
            ],
          ),
    );
  }

  void _showError(String message) {
    print('Error: $message');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 400;
    final padding = isSmallScreen ? 16.0 : 24.0;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
          onPressed: () => Navigator.of(context).pushReplacementNamed('/login'),
          tooltip: 'Volver al Login',
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_user, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            Text(
              'Verificación de Identidad',
              style: TextStyle(
                color: Colors.white,
                fontSize: isSmallScreen ? 18 : 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Camera Preview - HIGH QUALITY
          if (_isInitialized && _cameraController != null)
            Positioned.fill(child: CameraPreview(_cameraController!))
          else
            Container(
              color: Colors.black,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Inicializando cámara en alta calidad...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isSmallScreen ? 14 : 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Subtle Overlay
          if (_isInitialized)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(
                    0.1,
                  ), // Reduced opacity for better visibility
                ),
              ),
            ),

          // Frame for ID
          if (_isInitialized)
            Center(
              child: Container(
                width: size.width * 0.8,
                height: size.width * 0.8 / 1.586,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _captureReady ? Colors.green : Colors.white,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: (_captureReady ? Colors.green : Colors.white)
                          .withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),

          // Status Panel
          Positioned(
            top: 120,
            left: padding,
            right: padding,
            child: Container(
              padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.85),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.visibility,
                        color: Colors.white,
                        size: isSmallScreen ? 16 : 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Estado de Verificación',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isSmallScreen ? 14 : 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _faceDetected ? Colors.green : Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Rostro en la cédula',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isSmallScreen ? 12 : 14,
                          ),
                        ),
                      ),
                      Icon(
                        _faceDetected ? Icons.check_circle : Icons.cancel,
                        color: _faceDetected ? Colors.green : Colors.red,
                        size: isSmallScreen ? 16 : 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color:
                              _venezuelanTextDetected
                                  ? Colors.green
                                  : Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Texto "VENEZOLANO"',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isSmallScreen ? 12 : 14,
                          ),
                        ),
                      ),
                      Icon(
                        _venezuelanTextDetected
                            ? Icons.check_circle
                            : Icons.cancel,
                        color:
                            _venezuelanTextDetected ? Colors.green : Colors.red,
                        size: isSmallScreen ? 16 : 18,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Instructions
          Positioned(
            bottom: 180,
            left: padding,
            right: padding,
            child: Container(
              padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.85),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.blue,
                        size: isSmallScreen ? 16 : 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Captura en Alta Calidad',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isSmallScreen ? 14 : 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Coloca la cédula dentro del marco\n'
                    '• Asegúrate de que la foto sea visible\n'
                    '• Verifica que se lea "VENEZOLANO"\n'
                    '• Espera a que ambos indicadores estén en verde\n'
                    '• La imagen se guardará en máxima calidad',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: isSmallScreen ? 11 : 13,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          // Capture Button
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: _captureAndSave,
                child: Container(
                  width: isSmallScreen ? 70 : 80,
                  height: isSmallScreen ? 70 : 80,
                  decoration: BoxDecoration(
                    color: _captureReady ? Colors.green : Colors.grey,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (_captureReady ? Colors.green : Colors.grey)
                            .withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child:
                      _isProcessing
                          ? const CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          )
                          : Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: isSmallScreen ? 30 : 35,
                          ),
                ),
              ),
            ),
          ),

          // Ready indicator
          if (_captureReady)
            Positioned(
              bottom: 140,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 12 : 16,
                    vertical: isSmallScreen ? 6 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.3),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Text(
                    '¡Listo para capturar en alta calidad!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isSmallScreen ? 12 : 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector.close();
    _textRecognizer.close();
    super.dispose();
  }
}
