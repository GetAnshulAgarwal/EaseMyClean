import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoint.dart';
import '../core/storage/token_storage.dart';

class AuthProvider extends ChangeNotifier {
  bool loading = false;

  Future<bool> login(String email, String password) async {
    loading = true;
    notifyListeners();

    final response = await ApiClient.post(
      ApiEndpoints.login,
      {"email": email, "password": password},
    );

    loading = false;
    notifyListeners();

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await TokenStorage.saveToken(data['token']);
      return true;
    }
    return false;
  }
}
