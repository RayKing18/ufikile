import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class SmsService {
  static const platform = MethodChannel('ufikile.sms');

  static Future<void> sendDirectSms(String phoneNumber, String message) async {
    try {
      await platform.invokeMethod('sendDirectSms', {
        'phone': phoneNumber,
        'msg': message,
      });
      debugPrint("Direct SMS sent to $phoneNumber");
    } catch (e) {
      debugPrint("Failed to send SMS: $e");
    }
  }
}
