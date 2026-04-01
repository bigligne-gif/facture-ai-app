import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/facture_item.dart';

class OpenAIService {
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';
  static const String _prefKeyApiKey = 'openai_api_key';

  // ─── Gestion de la clé API ───────────────────────────────────────────────

  static Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefKeyApiKey);
  }

  static Future<void> saveApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKeyApiKey, apiKey.trim());
  }

  static Future<void> deleteApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefKeyApiKey);
  }

  static Future<bool> hasApiKey() async {
    final key = await getApiKey();
    return key != null && key.isNotEmpty && key.startsWith('sk-');
  }

  // ─── Analyse de la facture ───────────────────────────────────────────────

  static Future<FactureResult> analyserFacture(File imageFile) async {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('Clé API OpenAI non configurée. Veuillez l\'ajouter dans les paramètres.');
    }

    // Convertir l'image en base64
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    // Déterminer le type MIME
    final extension = imageFile.path.split('.').last.toLowerCase();
    final mimeType = extension == 'png' ? 'image/png' : 'image/jpeg';

    // Préparer le prompt
    final prompt = _buildPrompt();

    // Construire la requête
    final requestBody = {
      'model': 'gpt-4o',
      'max_tokens': 2000,
      'messages': [
        {
          'role': 'user',
          'content': [
            {
              'type': 'text',
              'text': prompt,
            },
            {
              'type': 'image_url',
              'image_url': {
                'url': 'data:$mimeType;base64,$base64Image',
                'detail': 'high',
              },
            },
          ],
        },
      ],
    };

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        final content = jsonResponse['choices'][0]['message']['content'] as String;
        return _parseResponse(content);
      } else if (response.statusCode == 401) {
        throw Exception('Clé API invalide. Veuillez vérifier votre clé OpenAI.');
      } else if (response.statusCode == 429) {
        throw Exception('Limite de requêtes atteinte. Veuillez réessayer dans quelques secondes.');
      } else if (response.statusCode == 400) {
        final errorBody = jsonDecode(response.body);
        throw Exception('Erreur API: ${errorBody['error']['message'] ?? 'Requête invalide'}');
      } else {
        throw Exception('Erreur serveur (${response.statusCode}). Réessayez plus tard.');
      }
    } on SocketException {
      throw Exception('Pas de connexion internet. Vérifiez votre réseau.');
    } on http.ClientException {
      throw Exception('Erreur de connexion. Vérifiez votre réseau.');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Erreur inattendue: $e');
    }
  }

  // ─── Prompt ──────────────────────────────────────────────────────────────

  static String _buildPrompt() {
    return '''
Tu es un expert en lecture de factures. Analyse cette image de facture (qui peut être manuscrite ou imprimée) et extrait TOUS les articles/produits avec leurs quantités et prix.

INSTRUCTIONS IMPORTANTES:
1. Lis attentivement chaque ligne de la facture
2. Pour chaque article, identifie: description, quantité, prix unitaire
3. Calcule le total de chaque ligne: quantité × prix unitaire
4. Calcule le total global de toute la facture
5. Si la facture est en darija/arabe/français, traduis les descriptions en français
6. Si tu ne peux pas lire clairement un nombre, essaie de le déduire du contexte

Réponds UNIQUEMENT en JSON valide avec cette structure exacte:
{
  "fournisseur": "nom du fournisseur si visible",
  "numero_facture": "numéro si visible",
  "date": "date si visible",
  "devise": "MAD ou EUR ou USD ou autre devise détectée",
  "items": [
    {
      "description": "nom de l'article",
      "quantite": 2,
      "prix_unitaire": 15.50,
      "total": 31.00
    }
  ],
  "total_global": 31.00,
  "notes": "remarques éventuelles sur la lisibilité"
}

Si tu ne peux pas lire la facture du tout, retourne:
{
  "erreur": "description du problème",
  "items": [],
  "total_global": 0
}
''';
  }

  // ─── Parsing de la réponse ───────────────────────────────────────────────

  static FactureResult _parseResponse(String content) {
    // Nettoyer la réponse (enlever les markdown code blocks si présents)
    String cleanContent = content.trim();

    // Enlever ```json et ``` si présents
    if (cleanContent.startsWith('```json')) {
      cleanContent = cleanContent.substring(7);
    } else if (cleanContent.startsWith('```')) {
      cleanContent = cleanContent.substring(3);
    }
    if (cleanContent.endsWith('```')) {
      cleanContent = cleanContent.substring(0, cleanContent.length - 3);
    }
    cleanContent = cleanContent.trim();

    try {
      final jsonData = jsonDecode(cleanContent) as Map<String, dynamic>;

      // Vérifier si c'est une erreur
      if (jsonData.containsKey('erreur')) {
        throw Exception(jsonData['erreur'].toString());
      }

      return FactureResult.fromJson(jsonData, content);
    } catch (e) {
      if (e is Exception) rethrow;
      // Si on ne peut pas parser le JSON, créer un résultat d'erreur
      throw Exception('Impossible de parser la réponse de l\'IA. Réessayez avec une image plus claire.');
    }
  }
}
