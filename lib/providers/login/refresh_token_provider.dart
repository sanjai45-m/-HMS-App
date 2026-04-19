import 'dart:async';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../main.dart' as AppNavigator;


class TokenService {
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  static Completer<bool>? _refreshCompleter;

  Future<bool> ensureValidAccessToken() async {

    final expiryString = await storage.read(key: 'token_expiry');
    final refreshToken = await storage.read(key: 'refresh_token');

    if (expiryString == null || refreshToken == null) {
      return false;
    }

    final expiry = DateTime.tryParse(expiryString);
    if (expiry == null) {
      return false;
    }

    if (DateTime.now().isBefore(expiry)) {
      return true;
    }

    if (_refreshCompleter != null) {
      try {
        final res = await _refreshCompleter!.future;
        return res;
      } catch (e) {
        return false;
      }
    }

    _refreshCompleter = Completer<bool>();
    try {
      final url = Uri.parse('${BaseUrl.apiUrl}RefreshToken/refresh-token');
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({"token": refreshToken, "userType": "User"}),
      );

      if (response.statusCode == 200) {
        String? newAccessToken = response.headers['access-token'];
        String? newRefreshToken = response.headers['refresh-token'];
        Map<String, dynamic>? body;
        if (response.body.isNotEmpty) {
          try {
            body = json.decode(response.body) as Map<String, dynamic>?;
          } catch (e) {
            body = null;
          }
        }

        if (newAccessToken == null && body != null) {
          if (body.containsKey('accessToken')) newAccessToken = body['accessToken']?.toString();
        }
        if (newRefreshToken == null && body != null) {
          if (body.containsKey('refreshToken')) newRefreshToken = body['refreshToken']?.toString();
        }

        final tokenExpiryMinutes = body != null ? (body['tokenExpiry'] is int ? body['tokenExpiry'] :
        (body['tokenExpiry'] != null ? int.tryParse(body['tokenExpiry'].toString()) : null)) : null;

        if (newAccessToken == null || newRefreshToken == null) {
          await storage.deleteAll();
          _refreshCompleter!.complete(false);
          _refreshCompleter = null;
          return false;
        }

        await storage.write(key: 'access_token', value: newAccessToken);

        if (tokenExpiryMinutes != null) {
          try {
            final newExpiry = DateTime.now().add(Duration(minutes: tokenExpiryMinutes));
            await storage.write(key: 'token_expiry', value: newExpiry.toIso8601String());
          } catch (e) {}
        } else {
          final fallbackExpiry = DateTime.now().add(const Duration(minutes: 30));
          await storage.write(key: 'token_expiry', value: fallbackExpiry.toIso8601String());
        }

        await storage.write(key: 'refresh_token', value: newRefreshToken);

        _refreshCompleter!.complete(true);
        _refreshCompleter = null;
        return true;
      } else {}
    } catch (e) {}

    try {
      await storage.deleteAll();
    } catch (e) {}

    if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
      _refreshCompleter!.complete(false);
    }
    _refreshCompleter = null;

    final navState = AppNavigator.navigatorKey.currentState;
    if (navState != null) {
      navState.pushNamedAndRemoveUntil('/login', (route) => false);
    } else {}
    return false;

  }
}

