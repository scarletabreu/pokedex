import 'package:graphql/client.dart';
import 'package:http/http.dart' as http;

import '../sync/sync_policy.dart';
import 'api_failure_simulator.dart';

class ApiHealthChecker {
  final GraphQLClient client;

  const ApiHealthChecker(this.client);

  Future<bool> checkService() async {
    if (ApiFailureSimulator.enabled.value) return false;
    try {
      final result = await client
          .query(
            QueryOptions(
              document: gql('query CheckService { pokemon(limit: 1) { id } }'),
              fetchPolicy: FetchPolicy.noCache,
            ),
          )
          .timeout(SyncPolicy.healthCheckTimeout);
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
          .timeout(SyncPolicy.healthCheckTimeout);
      return response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }
}
