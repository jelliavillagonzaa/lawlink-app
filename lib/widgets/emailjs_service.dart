import 'dart:math';
import 'dart:convert';
import 'package:http/http.dart' as http;

class EmailJsService {
  static const _serviceId = 'service_e5wy23o';
  static const _templateId = 'template_mzwpbve';
  static const _publicKey = 'PUB_RI_gnZ3aftpySMcpx';

  /// Generate a 6-digit OTP as a string
  String generateOtp({int length = 6}) {
    final rand = Random.secure();
    final code = List.generate(length, (_) => rand.nextInt(10)).join();
    return code;
  }

  /// Send OTP email via EmailJS
  Future<void> sendOtpEmail({
    required String toEmail,
    required String otpCode,
  }) async {
    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

    final payload = {
      'service_id': _serviceId,
      'template_id': _templateId,
      'user_id': _publicKey, // public key from EmailJS
      'template_params': {
        'to_email': toEmail,
        'otp_code': otpCode,
      },
    };

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to send OTP: ${response.body}');
    }
  }
}

final emailJsService = EmailJsService();