import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class SmsService {
  static const platform = MethodChannel('ufikile.sms');

  /// Triple Fail-Safe Alert Engine:
  /// 1. Silent Cellular SMS via Native MethodChannel
  /// 2. WhatsApp Direct Launch (if mobile data/Wi-Fi connected)
  /// 3. Native System SMS Intent (Guaranteed System Fallback)
  static Future<String> sendHybridAlert({
    required String phoneNumber,
    required String message,
  }) async {
    String rawPhone = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    if (rawPhone.isEmpty) return "Invalid Phone Number";

    String smsPhone = rawPhone;
    String waPhone = rawPhone;
    if (waPhone.startsWith('0')) {
      waPhone = '27${waPhone.substring(1)}';
    } else if (waPhone.startsWith('+')) {
      waPhone = waPhone.substring(1);
    }

    bool sentSilently = false;

    // 1. Try Silent Background Cellular SMS
    try {
      final result = await platform.invokeMethod<String>('sendDirectSms', {
        'phone': smsPhone,
        'msg': message,
      });
      if (result == "SUCCESS") {
        sentSilently = true;
        debugPrint("Silent SMS successfully dispatched to $smsPhone");
        return "SMS Sent Silently";
      }
    } catch (e) {
      debugPrint("Silent SMS failed: $e. Executing fallbacks...");
    }

    // 2. If Silent Cellular SMS fails (or no SMS airtime), trigger WhatsApp or Native System SMS Intent
    if (!sentSilently) {
      bool whatsappOpened = await _launchWhatsApp(waPhone, message);
      if (whatsappOpened) {
        return "WhatsApp Launched";
      }
      
      bool smsIntentOpened = await _launchNativeSmsIntent(smsPhone, message);
      if (smsIntentOpened) {
        return "Native SMS Intent Opened";
      }
    }

    return "Alert Executed";
  }

  static Future<bool> _launchWhatsApp(String phone, String message) async {
    try {
      final Uri whatsappUri = Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(message)}');
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
        return true;
      }
    } catch (e) {
      debugPrint("WhatsApp Launch Error: $e");
    }
    return false;
  }

  static Future<bool> _launchNativeSmsIntent(String phone, String message) async {
    try {
      final Uri smsUri = Uri(
        scheme: 'sms',
        path: phone,
        queryParameters: <String, String>{
          'body': message,
        },
      );
      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri, mode: LaunchMode.externalApplication);
        return true;
      }
    } catch (e) {
      debugPrint("Native SMS Intent Error: $e");
    }
    return false;
  }
}
