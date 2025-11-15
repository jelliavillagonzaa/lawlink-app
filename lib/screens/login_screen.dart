import 'package:flutter/material.dart';
import '../widgets/rounded_text_field.dart';
import 'register_screen.dart';
import 'main_portal_screen.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _userController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navy = const Color(0xFF0B2540);
    final gold = const Color(0xFFCFB04A);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 28.0,
              vertical: 20.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // small logo badge at top
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8.0,
                    horizontal: 12.0,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F6F8),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.gavel_rounded, color: navy, size: 20),
                      const SizedBox(width: 8.0),
                      Text(
                        'LawLink',
                        style: TextStyle(
                          color: navy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28.0),

                Text(
                  'WELCOME ON BOARD !',
                  style: TextStyle(
                    fontSize: 20.0,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 22.0),

                RoundedTextField(
                  controller: _userController,
                  hintText: 'Phone Number or Email',
                ),

                const SizedBox(height: 12.0),

                RoundedTextField(
                  controller: _passwordController,
                  hintText: 'Enter password:',
                  obscureText: true,
                  isPasswordField: true,
                ),

                const SizedBox(height: 22.0),

                // Login button with subtle glow like mock
                SizedBox(
                  width: 160,
                  height: 46,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: gold.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                      borderRadius: BorderRadius.circular(24.0),
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        final email = _userController.text.trim();
                        final pass = _passwordController.text;

                        if (email.isEmpty || pass.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please enter email and password'),
                            ),
                          );
                          return;
                        }

                        // Capture navigator and messenger before awaiting async calls
                        final navigator = Navigator.of(context);
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );

                          await authService.signIn(
                            email: email,
                            password: pass,
                          );

                          navigator.pop();
                          navigator.pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const MainPortalScreen(),
                            ),
                          );
                        } catch (e) {
                          navigator.pop();
                          messenger.showSnackBar(
                            SnackBar(content: Text(e.toString())),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: navy,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24.0),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Log In',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12.0),

                TextButton(
                  onPressed: () {
                    // TODO: wire forgot password
                  },
                  child: RichText(
                    text: TextSpan(
                      text: 'Forgot ',
                      style: TextStyle(color: Colors.black54),
                      children: [
                        TextSpan(
                          text: 'password?',
                          style: TextStyle(color: gold),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 6.0),

                GestureDetector(
                  onTap: () {
                    // navigate to register / sign up
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    );
                  },
                  child: Text.rich(
                    TextSpan(
                      text: "Don't have you account? ",
                      style: TextStyle(color: Colors.black87),
                      children: [
                        TextSpan(
                          text: 'Sign up',
                          style: TextStyle(
                            color: navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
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
