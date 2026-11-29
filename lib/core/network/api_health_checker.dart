import 'package:graphql/client.dart';
import 'package:http/http.dart' as http;

class ApiHealthChecker {
  final GraphQLClient client;

  const ApiHealthChecker(this.client);

  Future<bool> checkService() async {
    try {
      final result = await client
          .query(
            QueryOptions(
              document: gql('query CheckService { pokemon(limit: 1) { id } }'),
              fetchPolicy: FetchPolicy.noCache,
            ),
          )
          .timeout(const Duration(seconds: 5));
      final pokemon = result.data?['pokemon'];
      return !result.hasException && pokemon is List && pokemon.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> checkInternetAccess() async {
    try {
      final response = await http
          .get(Uri.parse('https://connectivitycheck.gstatic.com/generate_204'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }
}
