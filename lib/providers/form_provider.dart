import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api/api_endpoint.dart';
import '../core/storage/token_storage.dart';

class FormProvider extends ChangeNotifier {
  /// Text / normal fields
  final Map<String, dynamic> formData = {};

  /// File fields
  final Map<String, PlatformFile> files = {};

  // We keep track of which ticket we are currently working on
  int? _currentTicketId;

  /* -------------------- FORM FETCH & RESTORE -------------------- */

  /// Fetches the form structure AND loads saved progress for a SPECIFIC ticket
  Future<Map<String, dynamic>> fetchForm(int ticketId) async {
    _currentTicketId = ticketId; // Set the current ticket ID

    // Clear previous memory data to avoid mixing tickets
    formData.clear();
    files.clear();

    // 1. Load saved progress SPECIFICALLY for this ticket
    await _loadLocalProgress(ticketId);

    final token = await TokenStorage.getToken();

    final res = await http.get(
      Uri.parse(ApiEndpoints.baseUrl + ApiEndpoints.form),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception("Failed to load form: ${res.statusCode}");
    }
  }

  /* -------------------- LOCAL STORAGE LOGIC -------------------- */

  // Helper to get unique keys for each ticket
  String _getTextKey(int ticketId) => 'form_data_$ticketId';
  String _getFileKey(int ticketId) => 'form_files_$ticketId';

  Future<void> _saveLocalProgress() async {
    if (_currentTicketId == null) return; // Don't save if we don't know the ticket

    final prefs = await SharedPreferences.getInstance();
    final tId = _currentTicketId!;

    // Save Text Data with Ticket ID
    await prefs.setString(_getTextKey(tId), jsonEncode(formData));

    // Save File Paths with Ticket ID
    final Map<String, String?> filePaths = {};
    files.forEach((key, file) {
      if (file.path != null) {
        filePaths[key] = file.path;
      }
    });

    await prefs.setString(_getFileKey(tId), jsonEncode(filePaths));
  }

  Future<void> _loadLocalProgress(int ticketId) async {
    final prefs = await SharedPreferences.getInstance();

    // Load Text Data for THIS ticket
    final String? savedData = prefs.getString(_getTextKey(ticketId));
    if (savedData != null) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(savedData);
        formData.addAll(decoded);
      } catch (e) {
        debugPrint("Error loading saved text data: $e");
      }
    }

    // Load File Paths for THIS ticket
    final String? savedFiles = prefs.getString(_getFileKey(ticketId));
    if (savedFiles != null) {
      try {
        final Map<String, dynamic> decodedFiles = jsonDecode(savedFiles);
        decodedFiles.forEach((key, path) {
          if (path != null) {
            files[key] = PlatformFile(
              name: path.split('/').last,
              path: path,
              size: 0,
            );
          }
        });
      } catch (e) {
        debugPrint("Error loading saved files: $e");
      }
    }

    notifyListeners();
  }

  /// Clears saved data ONLY for the current ticket
  Future<void> clearLocalProgress() async {
    if (_currentTicketId == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_getTextKey(_currentTicketId!));
    await prefs.remove(_getFileKey(_currentTicketId!));

    formData.clear();
    files.clear();
    notifyListeners();
  }

  /* -------------------- FORM STATE HANDLERS -------------------- */

  void setText(String key, String value) {
    formData[key] = value;
    _saveLocalProgress();
    notifyListeners();
  }

  void addFile(String key, String filePath) {
    files[key] = PlatformFile(
      name: filePath.split('/').last,
      path: filePath,
      size: 0,
    );
    _saveLocalProgress();
    notifyListeners();
  }

  bool validateRequiredFields(List fields) {
    for (final f in fields) {
      final key = f['key'];

      if (f['required'] == true) {
        if (f['type'] == 'file' && !files.containsKey(key)) {
          return false;
        }
        if (f['type'] != 'file' && (!formData.containsKey(key) || formData[key].toString().isEmpty)) {
          return false;
        }
      }
    }
    return true;
  }

  /* -------------------- FORM SUBMIT -------------------- */

  Future<void> submitForm({
    required int ticketId,
    required String remark,
  }) async {
    final token = await TokenStorage.getToken();

    final request = http.MultipartRequest(
      "POST",
      Uri.parse(
        "${ApiEndpoints.baseUrl}/tickets/$ticketId/form-submit",
      ),
    );

    request.headers["Authorization"] = "Bearer $token";

    // Add text fields
    request.fields.addAll(
      formData.map((k, v) => MapEntry(k, v.toString())),
    );

    request.fields['remark'] = remark;

    // Add files
    for (final entry in files.entries) {
      if (entry.value.path != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            entry.key,
            entry.value.path!,
          ),
        );
      }
    }

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200 || response.statusCode == 201) {
      // SUCCESS! Clear the saved progress for THIS ticket
      await clearLocalProgress();
    } else {
      throw Exception("Form submission failed: $responseBody");
    }
  }
}