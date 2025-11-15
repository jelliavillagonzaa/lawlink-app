import 'dart:math';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';

class EmailService {
  // EmailJS configuration - REPLACE with your actual credentials
  static const String serviceId = 'service_pqzknfs';
  static const String templateId = 'template_shfywvw';
  static const String publicKey = 'RI_gnZ3aftpySMcpx';
  static const String apiUrl = 'https://api.emailjs.com/api/v1.0/email/send';

  /// Generate a random 6-digit OTP
  static String generateOTP() {
    return (Random().nextInt(900000) + 100000).toString();
  }

  /// Send OTP to email via EmailJS
  /// Sends an OTP email. Returns `null` on success, or an error message on failure.
  static Future<String?> sendOTPEmail({
    required String email,
    required String otp,
    required String userName,
  }) async {
    try {
      debugPrint('[EmailJS] Sending OTP to $email');
      debugPrint('[EmailJS] Service ID: $serviceId');
      debugPrint('[EmailJS] Template ID: $templateId');
      debugPrint('[EmailJS] Public Key: $publicKey');

      final payload = {
        'service_id': serviceId,
        'template_id': templateId,
        'user_id': publicKey,
        'template_params': {
          'to_email': email,
          'user_name': userName,
          'otp_code': otp,
        },
      };

      debugPrint('[EmailJS] Payload: ${jsonEncode(payload)}');

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      debugPrint('[EmailJS] Response status: ${response.statusCode}');
      debugPrint('[EmailJS] Response body: ${response.body}');

      if (response.statusCode == 200) {
        debugPrint('[EmailJS] OTP sent successfully!');
        return null;
      } else {
        // Return error message for UI
        String message = 'Failed to send OTP (status ${response.statusCode})';
        try {
          final parsed = jsonDecode(response.body);
          if (parsed is Map && parsed['message'] != null) {
            message = parsed['message'].toString();
          }
        } catch (_) {}
        debugPrint('[EmailJS] Error: $message');
        return message;
      }
    } catch (e) {
      debugPrint('[EmailJS] Exception: $e');
      return 'Error sending OTP: $e';
    }
  }

  /// Validate OTP (in production, validate against server-side stored OTP)
  static bool validateOTP(String enteredOTP, String sentOTP) {
    return enteredOTP == sentOTP;
  }
}
