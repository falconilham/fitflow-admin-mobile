import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  static const String _envApiUrl = String.fromEnvironment('API_URL');

  static String get baseUrl => _envApiUrl.isNotEmpty
      ? _envApiUrl
      : (dotenv.env['API_URL'] ?? 'https://api.fitflow.id');
}
