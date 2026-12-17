import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/employee.dart';

/// Override with: --dart-define=API_BASE_URL=http://192.168.1.10:8000
const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

String get apiBaseUrl {
  if (_definedBaseUrl.isNotEmpty) return _definedBaseUrl;
  // Android emulator reaches the host machine at 10.0.2.2.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000';
  }
  return 'http://localhost:8000';
}

/// Error from the API. [fieldErrors] holds Laravel validation messages (422).
class ApiException implements Exception {
  ApiException(this.message, {this.fieldErrors = const {}});
  final String message;
  final Map<String, String> fieldErrors;

  @override
  String toString() => message;
}

abstract class EmployeeRepository {
  Future<List<Employee>> fetchEmployees();
  Future<Employee> create(EmployeeInput input);
  Future<Employee> update(int id, EmployeeInput input);
  Future<void> delete(int id);
}

class EmployeeService implements EmployeeRepository {
  EmployeeService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  Uri _uri([int? id]) =>
      Uri.parse('$apiBaseUrl/api/employees${id == null ? '' : '/$id'}');

  @override
  Future<List<Employee>> fetchEmployees() async {
    final res = await _run(() => _client.get(_uri(), headers: _headers));
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return (body['data'] as List)
        .map((e) => Employee.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Employee> create(EmployeeInput input) async {
    final res = await _run(() =>
        _client.post(_uri(), headers: _headers, body: jsonEncode(input.toJson())));
    return _single(res);
  }

  @override
  Future<Employee> update(int id, EmployeeInput input) async {
    final res = await _run(() => _client.put(_uri(id),
        headers: _headers, body: jsonEncode(input.toJson())));
    return _single(res);
  }

  @override
  Future<void> delete(int id) async {
    await _run(() => _client.delete(_uri(id), headers: _headers));
  }

  Employee _single(http.Response res) => Employee.fromJson(
      (jsonDecode(res.body) as Map<String, dynamic>)['data']
          as Map<String, dynamic>);

  /// Runs a request, converting failures into [ApiException].
  Future<http.Response> _run(Future<http.Response> Function() call) async {
    final http.Response res;
    try {
      res = await call().timeout(const Duration(seconds: 15));
    } catch (_) {
      throw ApiException(
          'Cannot reach the server at $apiBaseUrl. Is the API running?');
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return res;

    if (res.statusCode == 422) {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final errors = (body['errors'] as Map<String, dynamic>? ?? {}).map(
          (k, v) => MapEntry(k, (v as List).first.toString()));
      throw ApiException(
          body['message']?.toString() ?? 'Please fix the highlighted fields.',
          fieldErrors: errors);
    }
    throw ApiException('Server returned ${res.statusCode}');
  }
}
