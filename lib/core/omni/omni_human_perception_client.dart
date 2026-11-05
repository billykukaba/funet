import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:funet/core/network/funet_api_endpoints.dart';

/// Client FUNET vers la couche de perception OMNI Core.
///
/// N'envoie une capture que si le consentement correspondant est GRANTED.
class OmniHumanPerceptionClient {
  const OmniHumanPerceptionClient({this.baseUrl});

  final String? baseUrl;

  String get _base => baseUrl ?? FunetApiEndpoints.omniBaseUrl;

  Uri _uri(String path) => Uri.parse('$_base$path');

  static bool granted(Map<String, String> consents, String channel) =>
      consents[channel] == 'GRANTED';

  /// Corps JSON minimal. Les flux refusés ne quittent pas l'appareil.
  static Map<String, dynamic> perceiveBody({
    required String userId,
    required Map<String, String> consents,
    Map<String, dynamic>? vision,
    Map<String, dynamic>? audio,
    Map<String, dynamic>? vitals,
    Map<String, dynamic>? screen,
  }) {
    return {
      'user_id': userId,
      'sensitive_data': true,
      if (granted(consents, 'camera') && vision != null) 'vision': vision,
      if (granted(consents, 'microphone') && audio != null) 'audio': audio,
      if (granted(consents, 'vital') && vitals != null) 'vitals': vitals,
      if (granted(consents, 'screen') && screen != null) 'screen': screen,
    };
  }

  Future<Map<String, dynamic>> setConsent({
    required String userId,
    required String channel,
    required String state,
  }) {
    return _post('/human_perception/consent', {
      'user_id': userId,
      'channel': channel,
      'state': state,
    });
  }

  Future<Map<String, dynamic>> perceive(Map<String, dynamic> body) {
    return _post('/human_perception/perceive', body);
  }

  Future<Map<String, dynamic>> writing({
    required String userId,
    required String text,
    String mode = 'SUGGEST',
  }) {
    return _post('/human_perception/writing', {
      'user_id': userId,
      'payload': {'text': text, 'mode': mode},
    });
  }

  Future<Map<String, dynamic>> calm({
    required String userId,
    required String situation,
  }) {
    return _post('/human_perception/calm', {
      'user_id': userId,
      'payload': {'situation': situation},
    });
  }

  Future<Map<String, dynamic>> performance({
    required String userId,
    required String situation,
  }) {
    return _post('/human_perception/performance', {
      'user_id': userId,
      'payload': {'situation': situation},
    });
  }

  Future<Map<String, dynamic>> rehearsal({
    required String userId,
    required String scenario,
  }) {
    return _post('/human_perception/rehearsal', {
      'user_id': userId,
      'payload': {'scenario': scenario},
    });
  }

  Future<Map<String, dynamic>> forget(String userId) async {
    final response = await http
        .delete(_uri('/human_perception/state/$userId'))
        .timeout(const Duration(seconds: 8));
    return _decode(response);
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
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
      return {
        'ok': false,
        'status': response.statusCode,
        'detail': response.body,
      };
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return {'ok': false, 'detail': 'unexpected_payload'};
  }
}
