import 'dart:convert';

import 'package:http/http.dart' as http;

import 'message.dart';

/// Every call to the backend is in this file. A failed call throws an [ApiException].
class ApiException implements Exception {}

class Api {
  Api(this.baseUrl, [http.Client? client]) : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Future<List<Message>> list() async {
    final json = await _send('GET', '');
    return [for (final item in json['messages']) Message.fromJson(item)];
  }

  Future<Message> get(int id) => _sendOne('GET', '/$id');

  Future<Message> add(String customer, String text) => _sendOne('POST', '', {'customer': customer, 'text': text});

  Future<Message> update(int id, {Status? status, Urgency? urgency, String? reply}) =>
      _sendOne('PATCH', '/$id', {'status': ?status?.apiName, 'urgency': ?urgency?.name, 'reply': ?reply});

  Future<Message> retryAi(int id) => _sendOne('POST', '/$id/retry-ai');

  /// For the calls that answer with one message.
  Future<Message> _sendOne(String method, String path, [Map<String, dynamic>? body]) async =>
      Message.fromJson(await _send(method, path, body));

  Future<Map<String, dynamic>> _send(String method, String path, [Map<String, dynamic>? body]) async {
    try {
      final request = http.Request(method, Uri.parse('$baseUrl/api/messages$path'));
      if (body != null) {
        request.headers['content-type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      final response = await _client.send(request).then(http.Response.fromStream).timeout(const Duration(seconds: 10));
      if (response.statusCode >= 400) throw ApiException();
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw ApiException(); // no network, wrong address, timeout or an error answer
    }
  }
}
