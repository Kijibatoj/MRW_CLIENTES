import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:http/http.dart' as http;
import 'dart:convert';

class OCRService {
  static const String _verifik_api_url = 'https://api.verifik.co/v2/ve/cedula';

  // Simulated OCR extraction focused only on cedula number
  static Future<OCRResult> extractCedulaNumber(String imagePath) async {
    try {
      final file = File(imagePath);
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('No se pudo procesar la imagen');
      }

      // Simulate OCR extraction of cedula number only
      // In a real implementation, you would use Google ML Kit or similar
      await Future.delayed(Duration(seconds: 2)); // Simulate processing time

      // Extract only the cedula number (format V-XX.XXX.XXX)
      String extractedCedulaNumber = await _simulateOCRExtraction(image);

      return OCRResult(
        cedulaNumber: extractedCedulaNumber,
        isValid: _isValidCedulaFormat(extractedCedulaNumber),
      );
    } catch (e) {
      throw Exception('Error al extraer número de cédula: $e');
    }
  }

  // Validate cedula using Verifik API with fallback
  static Future<CedulaValidationResult> validateCedulaWithAPI(
    String cedulaNumber,
  ) async {
    try {
      // Clean the cedula number (remove V- prefix if present)
      String cleanCedulaNumber = cedulaNumber
          .replaceAll('V-', '')
          .replaceAll('.', '');

      print('Validating cedula: $cedulaNumber');
      print('Clean cedula number: $cleanCedulaNumber');

      final response = await http
          .get(
            Uri.parse('$_verifik_api_url?documentNumber=$cleanCedulaNumber'),
            headers: {
              'Content-Type': 'application/json',
              'User-Agent': 'MRW-App/1.0',
            },
          )
          .timeout(Duration(seconds: 10));

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true) {
          return CedulaValidationResult(
            isValid: true,
            cedulaNumber: cedulaNumber,
            fullName: data['data']['fullName'] ?? '',
            message: 'Cédula válida',
            apiData: data['data'],
          );
        } else {
          return CedulaValidationResult(
            isValid: false,
            cedulaNumber: cedulaNumber,
            fullName: '',
            message: data['message'] ?? 'Cédula no válida',
            apiData: null,
          );
        }
      } else if (response.statusCode == 401) {
        print('401 Error - Using offline validation');
        // Fallback to offline validation
        return _validateOffline(cedulaNumber);
      } else if (response.statusCode == 404) {
        return CedulaValidationResult(
          isValid: false,
          cedulaNumber: cedulaNumber,
          fullName: '',
          message: 'Número de cédula no encontrado en la base de datos',
          apiData: null,
        );
      } else {
        return CedulaValidationResult(
          isValid: false,
          cedulaNumber: cedulaNumber,
          fullName: '',
          message: 'Error del servidor (${response.statusCode})',
          apiData: null,
        );
      }
    } catch (e) {
      print('API Error: $e');

      // Fallback to offline validation on any error
      return _validateOffline(cedulaNumber);
    }
  }

  // Offline validation fallback
  static CedulaValidationResult _validateOffline(String cedulaNumber) {
    print('Using offline validation for: $cedulaNumber');

    // Basic format validation
    if (!_isValidCedulaFormat(cedulaNumber)) {
      return CedulaValidationResult(
        isValid: false,
        cedulaNumber: cedulaNumber,
        fullName: '',
        message: 'Formato de cédula inválido',
        apiData: null,
      );
    }

    // Extract number for validation
    String numberOnly = cedulaNumber.replaceAll('V-', '').replaceAll('.', '');

    // Check if it's a valid range (Venezuelan cedulas are typically 7-8 digits)
    if (numberOnly.length < 7 || numberOnly.length > 8) {
      return CedulaValidationResult(
        isValid: false,
        cedulaNumber: cedulaNumber,
        fullName: '',
        message: 'Número de cédula fuera del rango válido',
        apiData: null,
      );
    }

    // For demo purposes, generate a mock validation
    // In a real app, you might have a local database or different validation logic
    return CedulaValidationResult(
      isValid: true,
      cedulaNumber: cedulaNumber,
      fullName: 'USUARIO VALIDADO OFFLINE',
      message: 'Cédula validada localmente (servicio en línea no disponible)',
      apiData: {
        'offline_validation': true,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  // Simulate OCR extraction for demo purposes
  static Future<String> _simulateOCRExtraction(img.Image image) async {
    // In a real implementation, this would use actual OCR
    // For demo purposes, we'll return a sample cedula number

    // Simulate different scenarios for testing
    final random = DateTime.now().millisecondsSinceEpoch % 3;

    switch (random) {
      case 0:
        return 'V-12.345.678';
      case 1:
        return 'V-87.654.321';
      default:
        return 'V-24.681.357';
    }
  }

  // Validate cedula format
  static bool _isValidCedulaFormat(String cedula) {
    // Venezuelan cedula format: V-XX.XXX.XXX or V-XXXXXXXX
    final regexWithDots = RegExp(r'^V-\d{1,2}\.\d{3}\.\d{3}$');
    final regexWithoutDots = RegExp(r'^V-\d{7,8}$');

    return regexWithDots.hasMatch(cedula) || regexWithoutDots.hasMatch(cedula);
  }

  // Extract region from image for cedula number area
  static Future<Uint8List> extractCedulaRegion(String imagePath) async {
    try {
      final file = File(imagePath);
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('No se pudo procesar la imagen');
      }

      // Define the region where cedula number is typically located
      // Based on Venezuelan ID layout: bottom center area
      final int regionX = (image.width * 0.1).round();
      final int regionY = (image.height * 0.7).round();
      final int regionWidth = (image.width * 0.8).round();
      final int regionHeight = (image.height * 0.2).round();

      // Extract the region
      final extractedRegion = img.copyCrop(
        image,
        x: regionX,
        y: regionY,
        width: regionWidth,
        height: regionHeight,
      );

      // Convert to bytes
      final pngBytes = img.encodePng(extractedRegion);
      return Uint8List.fromList(pngBytes);
    } catch (e) {
      throw Exception('Error al extraer región de cédula: $e');
    }
  }
}

// Updated OCR Result class - only cedula number
class OCRResult {
  final String cedulaNumber;
  final bool isValid;

  OCRResult({required this.cedulaNumber, required this.isValid});

  @override
  String toString() {
    return 'OCRResult(cedulaNumber: $cedulaNumber, isValid: $isValid)';
  }
}

// New class for API validation results
class CedulaValidationResult {
  final bool isValid;
  final String cedulaNumber;
  final String fullName;
  final String message;
  final Map<String, dynamic>? apiData;

  CedulaValidationResult({
    required this.isValid,
    required this.cedulaNumber,
    required this.fullName,
    required this.message,
    this.apiData,
  });

  @override
  String toString() {
    return 'CedulaValidationResult(isValid: $isValid, cedulaNumber: $cedulaNumber, fullName: $fullName, message: $message)';
  }
}
