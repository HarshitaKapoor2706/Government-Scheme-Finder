import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../utils/json_utils.dart';
import '../models/scheme.dart';
import '../models/user_profile.dart';
import '../models/recommendation.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);
  @override
  String toString() => message;
}

// Network layer: widgets do not contain SQL or eligibility rules.
class ApiService {
  ApiService._();
  static final instance = ApiService._();
  final storage = const FlutterSecureStorage();
  final client = http.Client();
  final auth = ValueNotifier<bool>(false);
  String? token;

  Future<void> restore() async {
    token = await storage.read(key: 'jwt');
    auth.value = token?.isNotEmpty ?? false;
  }

  Future<void> logout() async {
    token = null;
    auth.value = false;
    await storage.delete(key: 'jwt');
  }

  Future<dynamic> request(
    String method,
    String path, {
    Json? body,
    Map<String, String>? query,
    bool protected = false,
  }) async {
    final root = apiBaseUrl.replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$root$path').replace(queryParameters: query);
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (protected) {
      if (token == null) throw const ApiException('Please sign in first.');
      headers['Authorization'] = 'Bearer $token';
    }
    http.Response response;
    try {
      final req = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) req.body = jsonEncode(body);
      final streamed = await client.send(req).timeout(const Duration(seconds: 20));
      response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const ApiException('Server timed out. Please try again.');
    } on http.ClientException {
      throw const ApiException('Cannot reach the backend. Check Spring Boot and your phone connection.');
    }
    final raw = utf8.decode(response.bodyBytes, allowMalformed: true);
    dynamic data;
    if (raw.isNotEmpty) {
      try { data = jsonDecode(raw); } catch (_) { data = raw; }
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return data;
    if (response.statusCode == 401 && protected) {
      await logout();
      throw const ApiException('Your session expired. Please sign in again.');
    }
    if (response.statusCode == 403) {
      throw const ApiException('Access denied. Sign in again if necessary.');
    }
    final serverMessage = data is Map ? str(data['message']) : '';
    throw ApiException(
      response.statusCode < 500 && serverMessage.isNotEmpty &&
          serverMessage.length < 240 && serverMessage != 'No message available'
          ? serverMessage
          : switch (response.statusCode) {
              400 => 'Please check the information you entered.',
              401 => 'Incorrect email or password.',
              404 => 'Endpoint not found. Check the path in Swagger.',
              409 => 'This email or record already exists.',
              _ => 'Server returned HTTP ${response.statusCode}.',
            },
    );
  }

  Future<void> login(String email, String password) async {
    final result = await request('POST', '/api/auth/login',
        body: {'email': email, 'password': password});
    final jwt = result is Map ? str(result['token']) : '';
    if (jwt.isEmpty) throw const ApiException('Login response has no token.');
    await storage.write(key: 'jwt', value: jwt);
    token = jwt;
    auth.value = true;
  }

  Future<void> register(String name, String email, String password) async {
    await request('POST', '/api/auth/register',
        body: {'name': name, 'email': email, 'password': password});
  }

  Future<UserProfile> profile() async => UserProfile.fromJson(
    Json.from(await request('GET', profilePath, protected: true) as Map),
  );

  Future<void> saveProfile(UserProfile profile) async {
    await request('PUT', profilePath, body: profile.toUpdateJson(), protected: true);
  }

  Future<List<Recommendation>> recommendations() async =>
    rows(await request('GET', recommendationPath, protected: true))
        .map(Recommendation.fromJson).toList();

  Future<Scheme> scheme(int id) async => Scheme.fromJson(
    Json.from(await request('GET', '/api/schemes/$id') as Map),
  );

  Future<SchemePage> schemes({
    required int page,
    String keyword = '',
    String? state,
    String? category,
    String? level,
  }) async {
    final result = await request('GET', filterPath, query: {
      'page': '$page', 'size': '15',
      if (keyword.trim().isNotEmpty) 'keyword': keyword.trim(),
      if (state != null) 'state': state,
      if (category != null) 'category': category,
      if (level != null) 'level': level,
    });
    if (result is Map) return SchemePage.fromJson(Json.from(result));
    if (result is List) return SchemePage.fromJson({'content': result, 'last': true});
    throw const ApiException('Unexpected scheme response. Check Swagger.');
  }
}
