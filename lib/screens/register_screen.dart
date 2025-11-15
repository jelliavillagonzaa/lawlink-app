import 'package:flutter/material.dart';
import '../widgets/rounded_text_field.dart';
import 'login_screen.dart';
import 'otp_verification_screen.dart';
import '../services/auth_service.dart';
import '../services/email_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navy = const Color(0xFF0B2540);
    final gold = const Color(0xFFCFB04A);

    return Scaffold(
      backgroundColor: navy,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 20.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo and title
                const SizedBox(height: 8.0),
                Icon(Icons.gavel_rounded, size: 72.0, color: gold),
                const SizedBox(height: 8.0),
                Text(
                  'LawLink',
                  style: TextStyle(
                    color: gold,
                    fontSize: 28.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18.0),

                // Heading
                Text(
                  'Welcome aboard! Lets\nset up your profile',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 18.0),

                // Form
                RoundedTextField(
                  controller: _nameController,
                  hintText: 'Full Name',
                ),
                const SizedBox(height: 12.0),

                RoundedTextField(
                  controller: _emailController,
                  hintText: 'Email',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12.0),

                RoundedTextField(
                  controller: _passwordController,
                  hintText: 'Enter password:',
                  obscureText: true,
                  isPasswordField: true,
                ),
                const SizedBox(height: 12.0),

                RoundedTextField(
                  controller: _confirmController,
                  hintText: 'Confirm Password:',
                  obscureText: true,
                  isPasswordField: true,
                ),

                const SizedBox(height: 20.0),

                // Register button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      // Validate
                      final name = _nameController.text.trim();
                      final email = _emailController.text.trim();
                      final pass = _passwordController.text;
                      final confirm = _confirmController.text;

                      if (name.isEmpty || email.isEmpty || pass.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please fill all fields'),
                          ),
                        );
                        return;
                      }

                      if (pass != confirm) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Passwords do not match'),
                          ),
                        );
                        return;
                      }

                      // Capture navigator and messenger before async gap
                      final navigator = Navigator.of(context);
                      final messenger = ScaffoldMessenger.of(context);

                      try {
                        // Step 1: Show loading dialog for signup
                        showDialog(
                          context: navigator.context,
                          barrierDismissible: false,
                          builder: (_) =>
                              const Center(child: CircularProgressIndicator()),
                        );

                        // Step 2: Create user account in Firebase
                        await authService.signUp(
                          email: email,
                          password: pass,
                          extraData: {'name': name},
                        );

                        if (!mounted) return;
                        navigator.pop(); // close progress dialog

                        // Step 3: Generate OTP
                        final otp = EmailService.generateOTP();

                        // Step 4: Send OTP via EmailJS
                        if (!mounted) return;

                        showDialog(
                          context: navigator.context,
                          barrierDismissible: false,
                          builder: (_) =>
                              const Center(child: CircularProgressIndicator()),
                        );

                        final sendResult = await EmailService.sendOTPEmail(
                          email: email,
                          otp: otp,
                          userName: name,
                        );

                        if (!mounted) return;
                        navigator.pop(); // close progress dialog

                        if (sendResult == null) {
                          // Navigate to OTP verification screen
                          navigator.pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => OTPVerificationScreen(
                                email: email,
                                generatedOTP: otp,
                                userName: name,
                              ),
                            ),
                          );
                        } else {
                          messenger.showSnackBar(
                            SnackBar(content: Text(sendResult)),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          navigator.pop(); // close progress dialog
                          messenger.showSnackBar(
                            SnackBar(content: Text('Error: ${e.toString()}')),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF203A74),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    child: const Text(
                      'REGISTER',
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12.0),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  child: Text.rich(
                    TextSpan(
                      text: 'Already have account? ',
                      style: const TextStyle(color: Colors.white70),
                      children: [
                        TextSpan(
                          text: 'Log In',
                          style: TextStyle(
                            color: gold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
