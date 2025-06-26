import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:permission_handler/permission_handler.dart';
import 'package:image/image.dart' as img;
import '../../core/utils/responsive_utils.dart';

class IdCapturePage extends StatefulWidget {
  const IdCapturePage({Key? key}) : super(key: key);

  @override
  State<IdCapturePage> createState() => _IdCapturePageState();
}

class _IdCapturePageState extends State<IdCapturePage> {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  String? _errorMessage;
  File? _capturedImage;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      setState(() {
        _errorMessage = 'No se encontró ninguna cámara disponible';
      });
      return;
    }

    final status = await Permission.camera.request();
    if (status.isDenied) {
      setState(() {
        _errorMessage = 'Se requiere permiso de cámara para continuar';
      });
      return;
    }

    _controller = CameraController(
      cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      setState(() {
        _isCameraInitialized = true;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al inicializar la cámara: $e';
      });
    }
  }

  void _mostrarPreviewSoloImagen({
    required String nombre,
    required String cedula,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('¿Esta es la cédula que deseas guardar?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_capturedImage != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(_capturedImage!, width: 260),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _capturedImage = null;
                });
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF413D60),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushReplacementNamed(
                  context,
                  '/register',
                  arguments: {'foto': _capturedImage?.path},
                );
              },
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _captureAndProcessWithCrop(
    double frameWidth,
    double frameHeight,
    double screenW,
    double screenH,
  ) async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    setState(() {
      _isProcessing = true;
    });
    try {
      final XFile image = await _controller!.takePicture();
      final File savedImage = File(image.path);
      // Carga la imagen y recorta solo el área del marco
      final bytes = await savedImage.readAsBytes();
      final decoded = await decodeImageFromList(bytes);
      // Calcula la región del recorte en la imagen original
      final double scaleX = decoded.width / screenW;
      final double scaleY = decoded.height / screenH;
      final double cropW = frameWidth * scaleX;
      final double cropH = frameHeight * scaleY;
      final double cropX = (screenW / 2 - frameWidth / 2) * scaleX;
      final double cropY = (screenH / 2 - frameHeight / 2) * scaleY;
      // Usa package:image para recortar
      final img.Image? original = img.decodeImage(bytes);
      img.Image? cropped;
      if (original != null) {
        cropped = img.copyCrop(
          original,
          x: cropX.round(),
          y: cropY.round(),
          width: cropW.round(),
          height: cropH.round(),
        );
      }
      File? finalFile;
      if (cropped != null) {
        final tempDir = await getTemporaryDirectory();
        final croppedPath = path.join(
          tempDir.path,
          'cedula_cropped_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        finalFile = File(croppedPath);
        await finalFile.writeAsBytes(img.encodeJpg(cropped));
      }
      setState(() {
        _capturedImage = finalFile ?? savedImage;
        _isProcessing = false;
      });
      // Solo mostrar preview de la imagen, sin OCR ni datos
      _mostrarPreviewSoloImagen(nombre: '', cedula: '');
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al capturar la imagen: $e';
        _isProcessing = false;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final spacing = ResponsiveUtils.getResponsiveSpacing(context);

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: padding,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                SizedBox(height: spacing),
                Text(
                  _errorMessage!,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: spacing * 2),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Volver'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!_isCameraInitialized) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF413D60), // Fondo azul MRW
      body: LayoutBuilder(
        builder: (context, constraints) {
          final spacing = ResponsiveUtils.getResponsiveSpacing(context);
          // Proporción real de cédula: 9cm x 6.3cm ≈ 1.43:1 (ancho:alto)
          const double cardAspectRatio = 1.43;
          const double minMargin =
              12; // margen mínimo reducido para acercar la cámara
          double maxWidth = constraints.maxWidth - minMargin * 2;
          double maxHeight =
              constraints.maxHeight -
              minMargin * 2 -
              120; // deja espacio para botón e instrucciones
          double frameWidth = maxWidth;
          double frameHeight = frameWidth / cardAspectRatio;
          if (frameHeight > maxHeight) {
            frameHeight = maxHeight;
            frameWidth = frameHeight * cardAspectRatio;
          }
          return Stack(
            children: [
              // Fondo azul MRW
              Container(color: const Color(0xFF413D60)),
              // Cámara solo dentro del marco
              Center(
                child: SizedBox(
                  width: frameWidth,
                  height: frameHeight,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child:
                        _controller != null && _controller!.value.isInitialized
                            ? CameraPreview(_controller!)
                            : const SizedBox.shrink(),
                  ),
                ),
              ),
              // Marco blanco
              Center(
                child: Container(
                  width: frameWidth,
                  height: frameHeight,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              // Indicaciones y botón
              Positioned(
                bottom: spacing * 2,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    Text(
                      'Coloca la cédula dentro del marco',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        shadows: [
                          Shadow(
                                                        color: Colors.black.withAlpha(128),
                            blurRadius: 5,
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: spacing),
                    if (_isProcessing)
                      const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      )
                    else
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF413D60),
                          padding: EdgeInsets.symmetric(
                            horizontal: spacing * 2,
                            vertical: spacing,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed:
                            () => _captureAndProcessWithCrop(
                              frameWidth,
                              frameHeight,
                              constraints.maxWidth,
                              constraints.maxHeight -
                                  120, // área útil sin botón
                            ),
                        child: Text(
                          'Capturar',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
