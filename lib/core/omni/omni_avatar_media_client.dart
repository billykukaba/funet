import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:funet/core/network/funet_api_endpoints.dart';

/// Client FUNET. Il n'anime pas un avatar et n'écrit aucun GIF.
class OmniAvatarMediaClient {
  const OmniAvatarMediaClient({this.baseUrl});

  static const producePath = '/omni/avatar-media/produce';
  static const chatPath = '/omni/avatar-media/chat';

  final String? baseUrl;

  String get _base => baseUrl ?? FunetApiEndpoints.omniBaseUrl;

  static Map<String, dynamic> avatarBody({
    required String userId,
    required List<String> photos,
    bool consent = false,
    String mode = 'static',
  }) {
    return {
      'user_id': userId,
      'kind': 'avatar',
      'photos': photos,
      'consent': consent,
      'mode': mode,
    };
  }

  static Map<String, dynamic> chatBody({
    required String userId,
    required String text,
  }) {
    return {
      'user_id': userId,
      'text': text,
      'consent': false,
      'avatar_id': '',
    };
  }

  Future<Map<String, dynamic>> suggest(String userId, String text) {
    return _post(chatPath, chatBody(userId: userId, text: text));
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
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
