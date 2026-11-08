
import 'package:http/http.dart' as http;

class ApiHealthChecker {
  static const String _healthUrl =
      'https://connectivitycheck.gstatic.com/generate_204';

  static Future<bool> checkInternetAccess() async {
    try {
      final response = await http
          .get(Uri.parse(_healthUrl))
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }
}
