import 'dart:convert';
import 'package:http/http.dart' as http;
import '../storage/token_storage.dart';
import 'api_endpoint.dart';

class ApiClient {
  static Future<http.Response> get(String url) async {
    final token = await TokenStorage.getToken();
    return http.get(
      Uri.parse(ApiEndpoints.baseUrl + url),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );
  }

  static Future<http.Response> post(String url, Map body) {
    return http.post(
      Uri.parse(ApiEndpoints.baseUrl + url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );
  }

  static Future<http.Response> put(String url, Map body) async {
    final token = await TokenStorage.getToken();
    return http.put(
      Uri.parse(ApiEndpoints.baseUrl + url),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );
  }
}
