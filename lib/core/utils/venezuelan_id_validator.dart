import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class VenezuelanIdValidator {
  // Características específicas de la cédula venezolana
  static const String HEADER_TEXT = "REPÚBLICA BOLIVARIANA DE VENEZUELA";
  static const String TITLE_TEXT = "CÉDULA DE IDENTIDAD";
  static const String NATIONALITY_TEXT = "VENEZOLANO";
  static const String NATIONALITY_TEXT_F = "VENEZOLANA";
  static const List<String> VALID_NATIONALITIES = [
    'V',
    'E',
  ]; // Venezolano, Extranjero

  // Regiones específicas de la cédula (porcentajes relativos)
  static const Map<String, Map<String, double>> REGIONS = {
    'header': {'x': 0.0, 'y': 0.0, 'width': 1.0, 'height': 0.15},
    'title': {'x': 0.0, 'y': 0.15, 'width': 1.0, 'height': 0.1},
    'photo': {'x': 0.65, 'y': 0.25, 'width': 0.35, 'height': 0.5},
    'cedula_number': {'x': 0.0, 'y': 0.25, 'width': 0.6, 'height': 0.15},
    'personal_data': {'x': 0.0, 'y': 0.4, 'width': 0.6, 'height': 0.4},
    'fingerprint': {'x': 0.0, 'y': 0.8, 'width': 0.3, 'height': 0.2},
    'signature': {'x': 0.3, 'y': 0.8, 'width': 0.35, 'height': 0.2},
  };

  /// Valida si una imagen corresponde a una cédula venezolana válida
  static Future<ValidationResult> validateVenezuelanId(File imageFile) async {
    try {
      // Usar OCR para detectar texto en la imagen
      final inputImage = InputImage.fromFile(imageFile);
      final textRecognizer = TextRecognizer();
      final RecognizedText recognizedText = await textRecognizer.processImage(
        inputImage,
      );

      final fullText = recognizedText.text.toUpperCase();

      // Validar que contiene texto indicativo de cédula venezolana
      if (!_hasVenezuelanText(fullText)) {
        return ValidationResult(
          isValid: false,
          errorMessage:
              "No se detectó texto característico de cédula venezolana",
        );
      }

      // Validar que tiene estructura básica de cédula
      if (!_hasBasicCedulaStructure(fullText)) {
        return ValidationResult(
          isValid: false,
          errorMessage:
              "La estructura del documento no corresponde a una cédula venezolana",
        );
      }

      await textRecognizer.close();

      return ValidationResult(isValid: true, errorMessage: null);
    } catch (e) {
      return ValidationResult(
        isValid: false,
        errorMessage: "Error al validar la cédula: $e",
      );
    }
  }

  /// Extrae la región de la foto de la cédula
  static Future<Uint8List?> extractPhotoRegion(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) return null;

      final photoRegion = REGIONS['photo']!;
      final cropX = (photoRegion['x']! * image.width).round();
      final cropY = (photoRegion['y']! * image.height).round();
      final cropWidth = (photoRegion['width']! * image.width).round();
      final cropHeight = (photoRegion['height']! * image.height).round();

      final croppedImage = img.copyCrop(
        image,
        x: cropX,
        y: cropY,
        width: cropWidth,
        height: cropHeight,
      );

      return Uint8List.fromList(img.encodePng(croppedImage));
    } catch (e) {
      print('Error extracting photo region: $e');
      return null;
    }
  }

  /// Extrae la región del número de cédula
  static Future<Uint8List?> extractCedulaNumberRegion(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) return null;

      final numberRegion = REGIONS['cedula_number']!;
      final cropX = (numberRegion['x']! * image.width).round();
      final cropY = (numberRegion['y']! * image.height).round();
      final cropWidth = (numberRegion['width']! * image.width).round();
      final cropHeight = (numberRegion['height']! * image.height).round();

      final croppedImage = img.copyCrop(
        image,
        x: cropX,
        y: cropY,
        width: cropWidth,
        height: cropHeight,
      );

      return Uint8List.fromList(img.encodePng(croppedImage));
    } catch (e) {
      print('Error extracting cedula number region: $e');
      return null;
    }
  }

  /// Valida el formato del número de cédula
  static bool isValidCedulaNumber(String cedulaNumber) {
    // Formato: V-12.345.678 o E-12.345.678
    final regex = RegExp(r'^[VE]-\d{1,2}\.\d{3}\.\d{3}$');
    return regex.hasMatch(cedulaNumber);
  }

  /// Extrae el número de cédula desde texto OCR
  static String? extractCedulaFromText(String text) {
    // Buscar patrones de cédula venezolana
    final regex = RegExp(r'[VE]-?\d{1,2}\.?\d{3}\.?\d{3}');
    final match = regex.firstMatch(text);

    if (match != null) {
      String cedula = match.group(0)!;
      // Normalizar formato
      cedula = cedula.replaceAll(RegExp(r'[^VE\d]'), '');
      if (cedula.length >= 8) {
        final nationality = cedula.substring(0, 1);
        final number = cedula.substring(1);
        if (number.length >= 7) {
          return '$nationality-${number.substring(0, number.length - 6)}.${number.substring(number.length - 6, number.length - 3)}.${number.substring(number.length - 3)}';
        }
      }
    }
    return null;
  }

  // Métodos privados de validación

  static bool _hasVenezuelanText(String text) {
    // Buscar palabras clave que indican que es una cédula venezolana
    final keywords = [
      'VENEZOLANO',
      'VENEZOLANA',
      'VENEZUELA',
      'REPÚBLICA BOLIVARIANA',
      'CÉDULA',
      'CEDULA',
      'IDENTIDAD',
    ];

    int foundKeywords = 0;
    for (final keyword in keywords) {
      if (text.contains(keyword)) {
        foundKeywords++;
      }
    }

    // Debe tener al menos 2 palabras clave características
    return foundKeywords >= 2;
  }

  static bool _hasBasicCedulaStructure(String text) {
    // Verificar que tiene estructura básica de cédula
    // Debe tener al menos un número que parezca cédula
    final cedulaPattern = RegExp(r'[VE][-\s]?\d{1,2}[.\s]?\d{3}[.\s]?\d{3}');
    final hasNumber = cedulaPattern.hasMatch(text);

    // Debe tener al menos uno de los textos oficiales
    final hasOfficialText =
        text.contains('VENEZOLANO') ||
        text.contains('VENEZOLANA') ||
        text.contains('VENEZUELA') ||
        text.contains('REPÚBLICA');

    return hasNumber || hasOfficialText;
  }
}

class ValidationResult {
  final bool isValid;
  final String? errorMessage;
  final Map<String, dynamic>? extractedData;

  ValidationResult({
    required this.isValid,
    this.errorMessage,
    this.extractedData,
  });
}

class CedulaData {
  final String? number;
  final String? nationality;
  final String? names;
  final String? lastNames;
  final String? birthDate;
  final String? sex;
  final Uint8List? photoBytes;

  CedulaData({
    this.number,
    this.nationality,
    this.names,
    this.lastNames,
    this.birthDate,
    this.sex,
    this.photoBytes,
  });

  Map<String, dynamic> toMap() {
    return {
      'number': number,
      'nationality': nationality,
      'names': names,
      'lastNames': lastNames,
      'birthDate': birthDate,
      'sex': sex,
      'hasPhoto': photoBytes != null,
    };
  }
}
