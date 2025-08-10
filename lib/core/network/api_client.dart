import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';

class ApiClient {
  final http.Client client;
  final String baseUrl;

  ApiClient({http.Client? client, String? baseUrl})
    : client = client ?? http.Client(),
      baseUrl = baseUrl ?? AppConstants.baseUrl;

  // Generic GET request
  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await client
          .get(
            Uri.parse('$baseUrl$endpoint'),
            headers: {'Content-Type': 'application/json', ...?headers},
          )
          .timeout(Duration(milliseconds: AppConstants.apiTimeout));

      return _handleResponse(response);
    } catch (e) {
      throw NetworkFailure('Failed to fetch data: $e');
    }
  }

  // Generic POST request
  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await client
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: {'Content-Type': 'application/json', ...?headers},
            body: body != null ? json.encode(body) : null,
          )
          .timeout(Duration(milliseconds: AppConstants.apiTimeout));

      return _handleResponse(response);
    } catch (e) {
      throw NetworkFailure('Failed to post data: $e');
    }
  }

  // Generic PUT request
  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await client
          .put(
            Uri.parse('$baseUrl$endpoint'),
            headers: {'Content-Type': 'application/json', ...?headers},
            body: body != null ? json.encode(body) : null,
          )
          .timeout(Duration(milliseconds: AppConstants.apiTimeout));

      return _handleResponse(response);
    } catch (e) {
      throw NetworkFailure('Failed to update data: $e');
    }
  }

  // Generic DELETE request
  Future<Map<String, dynamic>> delete(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await client
          .delete(
            Uri.parse('$baseUrl$endpoint'),
            headers: {'Content-Type': 'application/json', ...?headers},
          )
          .timeout(Duration(milliseconds: AppConstants.apiTimeout));

      return _handleResponse(response);
    } catch (e) {
      throw NetworkFailure('Failed to delete data: $e');
    }
  }

  // Handle response and throw appropriate failures
  Map<String, dynamic> _handleResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        return json.decode(response.body) as Map<String, dynamic>;
      case 400:
        throw ValidationFailure('Bad request: ${response.body}');
      case 401:
        throw AuthenticationFailure('Unauthorized: ${response.body}');
      case 403:
        throw AuthenticationFailure('Forbidden: ${response.body}');
      case 404:
        throw ServerFailure('Not found: ${response.body}');
      case 500:
        throw ServerFailure('Internal server error: ${response.body}');
      default:
        throw ServerFailure('Unexpected error: ${response.statusCode}');
    }
  }

  void dispose() {
    client.close();
  }
}
