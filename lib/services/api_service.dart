import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  Future<List<dynamic>> fetchExternalChamados() async {
    try {
      final response = await http
          .get(Uri.parse('https://jsonplaceholder.typicode.com/posts?_limit=3'))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        throw ApiException('Falha ao carregar dados externos. Código: ${response.statusCode}');
      }

      return jsonDecode(response.body) as List<dynamic>;
    } catch (e) {
      throw ApiException('API indisponível no momento.');
    }
  }
}
