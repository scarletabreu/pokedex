import 'package:http/http.dart' as http;

class ApiHealthChecker {
  static const _healthUrl = 'https://beta.pokeapi.co/graphql/v1beta'; // Ajusta a tu endpoint real

  static Future<bool> checkInternetAccess() async {
    try {
      final response = await http.head(Uri.parse(_healthUrl))
          .timeout(const Duration(seconds: 3));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}