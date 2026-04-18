// ============================================================
// Integra Del Centro, S.C. - Sistema de Previos Aduanales
// Desarrollado por: Hiram Velazquez
// image_helper.dart — Procesamiento e identificación de imágenes
// ============================================================

import 'dart:convert';
import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

class ImageHelper {

  // ── Compresión normal para fotos de mercancía ──
  static Future<File?> compressImage(File file) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final targetPath =
          '${dir.path}/mercancia_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 82,
        minWidth: 1280,
        minHeight: 1280,
        format: CompressFormat.jpeg,
      );

      if (result == null) return null;
      return File(result.path);
    } catch (e) {
      print('Error al comprimir imagen: $e');
      return null;
    }
  }

  // ── Compresión optimizada para documentos (más nítida) ──
  static Future<File?> compressDocument(File file) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final targetPath =
          '${dir.path}/documento_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 92,
        minWidth: 1600,
        minHeight: 1600,
        format: CompressFormat.jpeg,
      );

      if (result == null) return null;
      return File(result.path);
    } catch (e) {
      print('Error al comprimir documento: $e');
      return null;
    }
  }

  // ── Detección de tipo de documento con IA (Claude) ──
  // Analiza la imagen y devuelve qué tipo de documento es.
  // Ejemplos de respuesta: "Factura", "BL / Conocimiento de Embarque",
  // "Pedimento", "Packing List", "Certificado de Origen", etc.
  static Future<String?> detectDocumentType(File imageFile) async {
    try {
      // Convertir imagen a base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      // Determinar el tipo de imagen
      final mimeType = 'image/jpeg';

      // Llamada a la API de Claude
      final response = await http.post(
        Uri.parse('https://api.anthropic.com/v1/messages'),
        headers: {
          'Content-Type': 'application/json',
          'anthropic-version': '2023-06-01',
        },
        body: jsonEncode({
          'model': 'claude-haiku-4-5-20251001', // Modelo rápido y ligero
          'max_tokens': 60,
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'image',
                  'source': {
                    'type': 'base64',
                    'media_type': mimeType,
                    'data': base64Image,
                  },
                },
                {
                  'type': 'text',
                  'text': '''Eres un experto en comercio exterior mexicano.
Analiza esta imagen y determina qué tipo de documento aduanal es.
Responde SOLO con el nombre del tipo de documento, sin explicación.
Ejemplos de respuesta válida:
- Pedimento
- Factura Comercial
- BL / Conocimiento de Embarque
- Packing List
- Certificado de Origen
- Carta de Encomienda
- DODA
- Declaración de Valor
- Permiso de Importación
- Otro Documento
Si no es un documento, responde: Mercancía''',
                },
              ],
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final texto = data['content'][0]['text'] as String;
        return texto.trim();
      } else {
        // Si falla la API, regresa tipo genérico sin romper la app
        print('API error ${response.statusCode}: ${response.body}');
        return 'Documento';
      }
    } catch (e) {
      print('Error al detectar documento: $e');
      return 'Documento'; // Valor de respaldo
    }
  }
}