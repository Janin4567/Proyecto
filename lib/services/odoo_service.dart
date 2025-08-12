import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'auth_manager.dart';

class OdooService {
  // Usa la misma clave que tengas en .env (aquí ODOO_URL).
  final String baseUrl = dotenv.get(
    'ODOO_URL',
  ); // o cambia a ODOO_BASE_URL si prefieres
  final String db = dotenv.get('ODOO_DB');

  final http.Client _client = http.Client(); // cliente IO (Android/iOS/desktop)

  Future<int?> login({
    required String login,
    String? password, // si no mandas password, usará token
    String? apiKeyOverride, // token opcional desde la UI
  }) async {
    final pass =
        apiKeyOverride ?? password ?? dotenv.maybeGet('ODOO_DEFAULT_API_KEY');

    if (pass == null || pass.isEmpty) {
      throw Exception('Proporciona contraseña o API Key');
    }

    final uri = Uri.parse('$baseUrl/web/session/authenticate');
    final payload = {
      'jsonrpc': '2.0',
      'method': 'call',
      'params': {'db': db, 'login': login, 'password': pass},
    };

    final resp = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (resp.statusCode != 200) {
      throw Exception('HTTP ${resp.statusCode}: ${resp.body}');
    }

    final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
    if (decoded['error'] != null) {
      throw Exception(decoded['error'].toString());
    }

    final result = decoded['result'] as Map<String, dynamic>?;
    final uid = result?['uid'] as int?;

    // Capturar session_id (cookie)
    String? sessionId;
    final setCookie = resp.headers['set-cookie'];
    if (setCookie != null) {
      for (final p in setCookie.split(';')) {
        final kv = p.trim().split('=');
        if (kv.length == 2 && kv[0] == 'session_id') {
          sessionId = kv[1];
          break;
        }
      }
    }
    sessionId ??= result?['session_id'] as String?;

    if (uid != null && sessionId != null) {
      await AuthManager.instance.setSession(
        uid: uid,
        sessionId: sessionId,
        token: apiKeyOverride ?? password ?? '',
      );
      return uid;
    }
    return null;
  }

  Future<Map<String, dynamic>> callJsonRpc(
    String path,
    Map<String, dynamic> params,
  ) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = await AuthManager.instance.authHeaders();
    final body = jsonEncode({
      'jsonrpc': '2.0',
      'method': 'call',
      'params': params,
    });

    final resp = await _client.post(uri, headers: headers, body: body);
    if (resp.statusCode != 200) {
      throw Exception('HTTP ${resp.statusCode}: ${resp.body}');
    }
    final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
    if (decoded['error'] != null) {
      throw Exception(decoded['error'].toString());
    }
    return decoded['result'] as Map<String, dynamic>;
  }
}
