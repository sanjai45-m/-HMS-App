import 'package:flutter/services.dart';

class FileLogger {
  static final _channel = MethodChannel('app.channel.logger');
  static final _logBuffer = StringBuffer();

  static Future<void> log(String message) async {
    final timestamp = DateTime.now().toIso8601String();
    _logBuffer.writeln('[$timestamp] $message');
    try {
      await _channel.invokeMethod('writeFullLog', {
        'content': _logBuffer.toString(),
      });
    } catch (e) {
      print('Full log write failed: $e');
    }
  }
}
