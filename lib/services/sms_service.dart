import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class SmsService {
  static const platform = MethodChannel('ufikile.sms');

  static Future<String> sendDirectSms(String phoneNumber, String message) async {
    try {
      final result = await platform.invokeMethod<String>('sendDirectSms', {
        'phone': phoneNumber,
        'msg': message,
      });
      return result ?? "SMS Sent Successfully";
    } on PlatformException catch (e) {
      debugPrint("SMS Exception: ${e.code} - ${e.message}");
      return "SMS Failed: ${e.message ?? e.code}";
    } catch (e) {
      debugPrint("SMS Error: $e");
      return "SMS Error: $e";
    }
  }
}
