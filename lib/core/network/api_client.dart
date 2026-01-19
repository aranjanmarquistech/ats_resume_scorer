import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../error/exceptions.dart';

class ApiClient {
  final http.Client client;
  final String baseUrl;
  final String apiKey;

  ApiClient({required this.client, required this.baseUrl, required this.apiKey});

  String _cleanBase(String s) => s.endsWith('/') ? s.substring(0, s.length - 1) : s;

  Map<String, String> _headers() {
    final h = <String, String>{
      'Accept': 'application/json',
    };
    if (apiKey.isNotEmpty) h['X-API-Key'] = apiKey;
    return h;
  }

  Future<Map<String, dynamic>> getJson(String path) async {
    final uri = Uri.parse('${_cleanBase(baseUrl)}$path');
    final res = await client.get(uri, headers: _headers());
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException(res.body.isEmpty ? 'Request failed' : res.body, statusCode: res.statusCode);
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> postMultipart({
    required String path,
    required Uint8List resumeBytes,
    required String resumeFilename,
    Uint8List? jdBytes,
    String? jdFilename,
    String? jdText,
  }) async {
    final uri = Uri.parse('${_cleanBase(baseUrl)}$path');
    final req = http.MultipartRequest('POST', uri);
    req.headers.addAll(_headers());

    req.files.add(http.MultipartFile.fromBytes('resume', resumeBytes, filename: resumeFilename));

    if (jdBytes != null && jdFilename != null) {
      req.files.add(http.MultipartFile.fromBytes('jd_file', jdBytes, filename: jdFilename));
    }
    if (jdText != null && jdText.trim().isNotEmpty) {
      req.fields['jd_text'] = jdText.trim();
    }

    final streamed = await req.send();
    final body = await streamed.stream.bytesToString();
    print(body);


    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      throw ApiException(body.isEmpty ? 'Request failed' : body, statusCode: streamed.statusCode);
    }

    return jsonDecode(body) as Map<String, dynamic>;
  }
}

