import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/user.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class UserApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/users';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  UserApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<User>> fetchUsers() async {
    try {
      final response = await _client
          .get(
            Uri.parse(_baseUrl),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'Failed to load users (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const ApiException('Unexpected response format from server.');
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(User.fromJson)
          .toList();
    } on TimeoutException {
      throw const ApiException('Request timed out. Please try again.');
    } on SocketException {
      throw const ApiException(
        'No internet connection. Please check your network.',
      );
    } on FormatException {
      throw const ApiException('Failed to parse server response.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('An unexpected error occurred: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}
