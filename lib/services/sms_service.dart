import 'package:url_launcher/url_launcher.dart';

/// Handles offline emergency SMS dispatch using native system messaging intents.
class SmsService {
  /// Opens native SMS application populated with emergency body text and recipients.
  Future<bool> sendEmergencySms({
    required List<String> phoneNumbers,
    required String message,
  }) async {
    if (phoneNumbers.isEmpty) return false;

    // Filter out invalid or empty numbers
    final validNumbers = phoneNumbers.where((n) => n.trim().isNotEmpty).toList();
    if (validNumbers.isEmpty) return false;

    final String recipientString = validNumbers.join(',');
    final String encodedMessage = Uri.encodeComponent(message);

    // Platform URL scheme for SMS intent
    final Uri smsUri = Uri.parse('sms:$recipientString?body=$encodedMessage');

    try {
      if (await canLaunchUrl(smsUri)) {
        return await launchUrl(smsUri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback for devices with strict URL scheme checks
        final Uri fallbackUri = Uri(
          scheme: 'sms',
          path: recipientString,
          queryParameters: <String, String>{'body': message},
        );
        return await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      return false;
    }
  }

  /// Format custom emergency template string by substituting location placeholder
  String formatEmergencyMessage({
    required String template,
    required String locationString,
  }) {
    return template.replaceAll('{LOCATION}', locationString);
  }
}
