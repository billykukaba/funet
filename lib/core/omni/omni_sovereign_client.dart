import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:funet/core/network/funet_api_endpoints.dart';

/// Client FUNET pour les missions OMNI. Il n'exécute rien localement.
class OmniSovereignClient {
  const OmniSovereignClient({this.baseUrl});

  static const missionsPath = '/omni/sovereign/missions';
  static const eventsPath = '/omni/sovereign/events';

  final String? baseUrl;

  String get _base => baseUrl ?? FunetApiEndpoints.omniBaseUrl;

  static Map<String, dynamic> missionBody({
    required String userId,
    required String goal,
    List<String> grants = const [],
  }) {
    return {
      'user_id': userId,
      'goal': goal,
      'grants': grants,
      'confirm': false,
    };
  }

  static Map<String, dynamic> eventBody({
    required String userId,
    required String type,
    String screen = '',
    bool focus = false,
  }) {
    return {
      'user_id': userId,
      'type': type,
      'screen': screen,
      'focus': focus,
    };
  }

  Future<Map<String, dynamic>> startMission({
    required String userId,
    required String goal,
  }) {
    return _post(missionsPath, missionBody(userId: userId, goal: goal));
  }

  Future<Map<String, dynamic>> notify({
    required String userId,
    required String type,
    String screen = '',
    bool focus = false,
  }) {
    return _post(eventsPath,
        eventBody(userId: userId, type: type, screen: screen, focus: focus));
  }

  Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> body) async {
    final response = await http
        .post(
          Uri.parse('$_base$path'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 8));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return {'ok': false, 'status': response.statusCode};
    }
    final decoded = jsonDecode(response.body);
    return decoded is Map<String, dynamic> ? decoded : {'ok': false};
  }
}
