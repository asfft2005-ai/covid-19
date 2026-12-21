import 'dart:convert';

import 'package:http/http.dart' as http;

/// Worldwide COVID-19 totals from the public disease.sh API.
class CovidStats {
  const CovidStats({
    required this.cases,
    required this.recovered,
    required this.deaths,
    this.updated,
  });

  final int cases;
  final int recovered;
  final int deaths;
  final DateTime? updated;
}

class CovidStatsException implements Exception {
  const CovidStatsException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Fetches live worldwide COVID-19 case totals.
class CovidStatsService {
  CovidStatsService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static final Uri _endpoint =
      Uri.parse('https://disease.sh/v3/covid-19/all');

  Future<CovidStats> fetchWorldwide() async {
    try {
      final http.Response response =
          await _client.get(_endpoint).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw const CovidStatsException(
            'Could not load worldwide cases. Try again.');
      }
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const CovidStatsException('Unexpected response from server.');
      }
      final num? updatedMs = decoded['updated'] as num?;
      return CovidStats(
        cases: (decoded['cases'] as num?)?.toInt() ?? 0,
        recovered: (decoded['recovered'] as num?)?.toInt() ?? 0,
        deaths: (decoded['deaths'] as num?)?.toInt() ?? 0,
        updated: updatedMs == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(updatedMs.toInt()),
      );
    } on CovidStatsException {
      rethrow;
    } catch (_) {
      throw const CovidStatsException(
          'Could not load worldwide cases. Check your connection and try again.');
    }
  }

  void dispose() {
    _client.close();
  }
}
