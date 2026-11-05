import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:funet/core/network/funet_api_endpoints.dart';

/// Client FUNET vers le pipeline créatif OMNI. Aucun rendu n'est fait ici.
class OmniCreativeClient {
  const OmniCreativeClient({this.baseUrl});

  static const projectsPath = '/omni/creative/projects';
  static const jobsPath = '/omni/creative/jobs';

  final String? baseUrl;

  String get _base => baseUrl ?? FunetApiEndpoints.omniBaseUrl;

  Uri _uri(String path) => Uri.parse('$_base$path');

  static Map<String, dynamic> projectBody({
    required String userId,
    required String brief,
    List<Map<String, dynamic>> characters = const [],
  }) {
    return {
      'user_id': userId,
      'brief': brief,
      'characters': characters,
    };
  }

  static Map<String, dynamic> jobBody(String projectId, {bool autoRun = true}) {
    return {'project_id': projectId, 'auto_run': autoRun};
  }

  Future<Map<String, dynamic>> createProject({
    required String userId,
    required String brief,
  }) {
    return _post(projectsPath, projectBody(userId: userId, brief: brief));
  }

  Future<Map<String, dynamic>> createJob(String projectId) {
    return _post(jobsPath, jobBody(projectId));
  }

  Future<Map<String, dynamic>> readJob(String jobId) =>
      _get('$jobsPath/$jobId');

  Future<Map<String, dynamic>> cancelJob(String jobId) =>
      _post('$jobsPath/$jobId/cancel', {});

  Future<Map<String, dynamic>> retryJob(String jobId) =>
      _post('$jobsPath/$jobId/retry', {});

  Future<Map<String, dynamic>> _get(String path) async {
    final response =
        await http.get(_uri(path)).timeout(const Duration(seconds: 8));
    return _decode(response);
  }

  Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> body) async {
    final response = await http
        .post(
          _uri(path),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 8));
    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return {'ok': false, 'status': response.statusCode};
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) return decoded;
    return {'ok': false};
  }
}
