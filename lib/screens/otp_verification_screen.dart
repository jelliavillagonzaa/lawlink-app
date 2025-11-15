import 'package:flutter/material.dart';
import '../services/email_service.dart';

class OTPVerificationScreen extends StatefulWidget {
  final String email;
  final String generatedOTP;
  final String userName;

  const OTPVerificationScreen({
    super.key,
    required this.email,
    required this.generatedOTP,
    required this.userName,
  });

  @override
  State<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen> {
  late TextEditingController _otpController;
  bool _isLoading = false;
  String? _errorMessage;
  int _remainingTime = 120; // 2 minutes
  late String _currentOTP;

  @override
  void initState() {
    super.initState();
    _otpController = TextEditingController();
    _currentOTP = widget.generatedOTP;
    _startTimer();
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _remainingTime > 0) {
        setState(() => _remainingTime--);
        _startTimer();
      }
    });
  }

  void _verifyOTP() {
    final enteredOTP = _otpController.text.trim();

    if (enteredOTP.isEmpty) {
      setState(() => _errorMessage = 'Please enter the OTP');
      return;
    }

    if (enteredOTP.length != 6) {
      setState(() => _errorMessage = 'OTP must be 6 digits');
      return;
    }

    if (EmailService.validateOTP(enteredOTP, _currentOTP)) {
      // OTP is correct - navigate to main portal
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/mainPortal', (route) => false);
    } else {
      setState(() => _errorMessage = 'Invalid OTP. Please try again.');
    }
  }

  void _resendOTP() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final newOTP = EmailService.generateOTP();
    final sendResult = await EmailService.sendOTPEmail(
      email: widget.email,
      otp: newOTP,
      userName: widget.userName,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (sendResult == null) {
          // Update current expected OTP to the newly generated one
          _currentOTP = newOTP;
          _otpController.clear();
          _remainingTime = 120;
          _startTimer();
          _errorMessage = 'New OTP sent to ${widget.email}';
        } else {
          _errorMessage = sendResult;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0B2540);
    const gold = Color(0xFFCFB04A);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: navy,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Verify Email',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 40.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: gold.withValues(alpha: 0.1),
              ),
              child: Icon(Icons.mail_outline, size: 40, color: navy),
            ),
            const SizedBox(height: 20),

            // Title
            Text(
              'Verify Your Email',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: navy,
              ),
            ),
            const SizedBox(height: 12),

            // Description
            Text(
              'We sent a 6-digit code to\n${widget.email}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 28),

            // OTP input field
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                letterSpacing: 8,
              ),
              decoration: InputDecoration(
                hintText: '000000',
                hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.3)),
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: gold, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Error message
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(
                    color:
                        (_errorMessage!.toLowerCase().contains('invalid') ||
                            _errorMessage!.toLowerCase().contains('failed') ||
                            _errorMessage!.toLowerCase().contains('error'))
                        ? Colors.red
                        : Colors.green,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

            const SizedBox(height: 20),

            // Verify button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _verifyOTP,
                style: ElevatedButton.styleFrom(
                  backgroundColor: navy,
                  disabledBackgroundColor: Colors.grey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Verify OTP',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 16),

            // Resend section
            Column(
              children: [
                Text(
                  'Didn\'t receive the code?',
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                if (_remainingTime > 0)
                  Text(
                    'Resend in ${_remainingTime}s',
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  )
                else
                  TextButton(
                    onPressed: _isLoading ? null : _resendOTP,
                    child: Text(
                      'Resend OTP',
                      style: TextStyle(
                        color: gold,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
