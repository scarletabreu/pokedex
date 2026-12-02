import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql/client.dart';

import '../network/graphql_client_factory.dart';

final graphQLClientProvider = Provider<GraphQLClient>((ref) {
  return GraphQLClientFactory.create();
});
