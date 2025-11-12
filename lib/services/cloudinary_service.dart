// lib/services/cloudinary_service.dart

import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'api_service.dart'; // IMPORTANT : On utilise notre ApiService existant.

class CloudinaryService {
  // On utilise une instance de notre ApiService pour communiquer avec notre backend.
  final ApiService _apiService = ApiService();

  // On garde le principe du singleton pour la cohérence.
  static final CloudinaryService _instance = CloudinaryService._internal();
  factory CloudinaryService() => _instance;
  CloudinaryService._internal();

  /// Uploade un fichier sur Cloudinary en utilisant une signature sécurisée de notre backend.
  /// Retourne l'URL sécurisée du fichier uploadé, ou null en cas d'échec.
  Future<String?> uploadDocument(File file) async {
    try {
      // 1. OBTENIR LA SIGNATURE VIA ApiService (plus besoin de gérer le token ici).
      log('Demande de la signature à notre backend...');
      final signatureData = await _apiService.generateCloudinarySignature();

      final String cloudName = signatureData['cloudName'];
      final String apiKey = signatureData['apiKey'];
      final String signature = signatureData['signature'];
      final int timestamp = signatureData['timestamp'];
      final String folder = signatureData['folder'];

      // 2. PRÉPARER LA REQUÊTE POUR CLOUDINARY.
      // Cette partie de votre code était déjà parfaite.
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path),
        'api_key': apiKey,
        'timestamp': timestamp.toString(),
        'signature': signature,
        'folder': folder,
      });

      // 3. UPLOADER DIRECTEMENT VERS L'API DE CLOUDINARY.
      // On utilise une instance de Dio temporaire car cet appel ne va pas vers notre backend.
      log('Upload du fichier vers Cloudinary...');
      final uploadResponse = await Dio().post(
        'https://api.cloudinary.com/v1_1/$cloudName/auto/upload',
        data: formData,
      );

      // 4. RETOURNER L'URL SÉCURISÉE.
      if (uploadResponse.statusCode == 200 && uploadResponse.data?['secure_url'] != null) {
        final secureUrl = uploadResponse.data['secure_url'];
        log('Upload réussi. URL: $secureUrl');
        return secureUrl;
      } else {
        throw Exception('La réponse de Cloudinary est invalide ou l\'upload a échoué.');
      }
    } on DioException catch (e) {
      log('DioException lors de l\'upload: ${e.response?.data}');
      throw Exception('Erreur réseau lors de l\'upload du fichier.');
    } catch (e) {
      log('Erreur inattendue dans uploadDocument: $e');
      throw Exception('Une erreur est survenue lors du téléchargement du fichier.');
    }
  }
}
