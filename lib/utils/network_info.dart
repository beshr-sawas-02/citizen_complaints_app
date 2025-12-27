import 'dart:async';
import 'dart:io';

/// فحص الاتصال بالإنترنت
class NetworkInfo {
  NetworkInfo._();

  /// التحقق من وجود اتصال بالإنترنت
  static Future<bool> isConnected() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }

  /// التحقق من الاتصال مع timeout
  static Future<bool> isConnectedWithTimeout({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(timeout);
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}