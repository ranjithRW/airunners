import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class AIService {
  static const String _baseUrl = 'https://api.openai.com/v1/images/generations';

  // Reads the key securely from compile-time environment variables
  static const String _apiKey = String.fromEnvironment('OPENAI_API_KEY');

  Future<String?> generateCartoonAvatar({
    required File sourceImage, // Removed apiKey parameter
  }) async {
    try {
      if (_apiKey.isEmpty) {
        throw Exception("API Key configuration missing. Make sure --dart-define-from-file was used.");
      }

      const prompt = "Cute 3D Pixar-style running game character cartoon avatar, "
          "large head, small body, colorful athletic running clothes, full body, "
          "completely isolated on a solid transparent background, mobile game character asset.";

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey', // Using the secure environment key
        },
        body: jsonEncode({
          'model': 'dall-e-3',
          'prompt': prompt,
          'n': 1,
          'size': '1024x1024',
          'response_format': 'url',
        }),
      );

      if (response.statusCode != 200) {
        throw Exception("OpenAI API Error: ${response.body}");
      }

      final data = jsonDecode(response.body);
      final String? imageUrl = data['data']?[0]?['url'];

      if (imageUrl == null) return null;

      final imageRes = await http.get(Uri.parse(imageUrl));
      final docDir = await getApplicationDocumentsDirectory();
      final File localFile = File('${docDir.path}/ai_avatar_${DateTime.now().millisecondsSinceEpoch}.png');
      await localFile.writeAsBytes(imageRes.bodyBytes);

      return localFile.path;
    } catch (e) {
      rethrow;
    }
  }
}