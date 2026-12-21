import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test123/services/covid_stats_service.dart';

void main() {
  test('fetchWorldwide parses totals from the API response', () async {
    final MockClient client = MockClient((http.Request request) async {
      expect(request.url.toString(), 'https://disease.sh/v3/covid-19/all');
      return http.Response(
        '{"cases":21118494,"recovered":13200000,"deaths":760000,"updated":1628000000000}',
        200,
      );
    });
    final CovidStatsService service = CovidStatsService(client: client);
    final CovidStats stats = await service.fetchWorldwide();

    expect(stats.cases, 21118494);
    expect(stats.recovered, 13200000);
    expect(stats.deaths, 760000);
    expect(stats.updated, isNotNull);
  });

  test('fetchWorldwide throws a readable error on a bad status', () async {
    final MockClient client =
        MockClient((http.Request request) async => http.Response('error', 500));
    final CovidStatsService service = CovidStatsService(client: client);

    expect(service.fetchWorldwide(), throwsA(isA<CovidStatsException>()));
  });

  test('fetchWorldwide throws a readable error on invalid JSON', () async {
    final MockClient client = MockClient(
        (http.Request request) async => http.Response('not json', 200));
    final CovidStatsService service = CovidStatsService(client: client);

    expect(service.fetchWorldwide(), throwsA(isA<CovidStatsException>()));
  });
}
