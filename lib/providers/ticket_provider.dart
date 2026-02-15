import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoint.dart';
import '../core/storage/token_storage.dart';
import '../models/ticket_model.dart';

class TicketProvider extends ChangeNotifier {
  List<Ticket> tickets = [];
  bool loading = false;

  bool get isLoading => loading;

  /// Helper to get User ID from the stored JWT Token
  Future<int?> _getCurrentUserId() async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null) return null;

      // Decode the payload (the part between the two dots)
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final resp = utf8.decode(base64Url.decode(normalized));

      final payloadMap = jsonDecode(resp);
      return payloadMap['id']; // This extracts "id": 2 from your token
    } catch (e) {
      debugPrint("Error decoding token: $e");
      return null;
    }
  }

  Future<void> fetchTickets() async {
    loading = true;
    notifyListeners();

    try {
      final response = await ApiClient.get(ApiEndpoints.tickets);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        tickets = (data['tickets'] as List)
            .map((e) => Ticket.fromJson(e))
            .toList();
      } else {
        debugPrint("Error fetching tickets: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Exception fetching tickets: $e");
    }

    loading = false;
    notifyListeners();
  }


  Future<Ticket> updateStatus(int ticketId, String status) async {
    final userId = await _getCurrentUserId();

    final Map<String, dynamic> body = {
      "status": status, // Send 'accepted' to trigger the backend logic
    };

    if (status == 'accepted' && userId != null) {
      body['userId'] = userId;
    }

    final response = await ApiClient.put(
      "/tickets/$ticketId",
      body,
    );

    if (response.statusCode == 200) {
      // The JSON response provided shows "status": "open" and "userId": 2
      final updatedTicket = Ticket.fromJson(jsonDecode(response.body));

      // Refreshing list ensures the UI is in sync
      await fetchTickets();

      return updatedTicket;
    } else {
      throw Exception("Failed to update status.");
    }
  }
}