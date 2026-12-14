import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class Api {
  Api(this.client, {String? url}) : baseUrl = url ?? _defaultUrl();

  final http.Client client;
  final String baseUrl;

  static String _defaultUrl() {
    const configured = String.fromEnvironment('API_URL');
    if (configured.isNotEmpty) {
      return configured.replaceFirst(RegExp(r'/+$'), '');
    }
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return android ? 'http://10.0.2.2:8080/api' : 'http://localhost:8080/api';
  }

  Future<dynamic> request(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final req = http.Request(method, Uri.parse('$baseUrl/$path'));
    if (body != null) {
      req.headers['Content-Type'] = 'application/json; charset=utf-8';
      req.body = jsonEncode(body);
    }

    try {
      final response = await client
          .send(req)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 204) return null;
      final text = utf8.decode(response.bodyBytes);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (text.isNotEmpty && text.trimLeft().startsWith('{')) {
          final message = jsonDecode(text)['message'];
          if (message is String && message.isNotEmpty) {
            throw ApiException(message);
          }
        }
        throw ApiException(switch (response.statusCode) {
          400 => 'Vérifiez les informations saisies.',
          404 => 'Élément introuvable. Actualisez la liste.',
          409 => 'Cet élément est encore utilisé.',
          _ => 'Erreur du serveur (HTTP ${response.statusCode}).',
        });
      }
      return text.isEmpty ? null : jsonDecode(text);
    } on TimeoutException {
      throw const ApiException('Le serveur tarde à répondre. Réessayez.');
    } on http.ClientException {
      throw const ApiException(
        'Serveur inaccessible. Vérifiez la connexion à Spring Boot.',
      );
    } on FormatException {
      throw const ApiException('La réponse du serveur est illisible.');
    }
  }
}
