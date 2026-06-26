import 'package:flutter/material.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  void _handleSignUp() {
    debugPrint('Sign Up Clicked');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                const Text('Sign Up',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Join our app and look for new movies',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFBBBBBB), fontSize: 13)),
                const SizedBox(height: 30),

                _buildInputField(
                    icon: Icons.email,
                    controller: _emailController,
                    placeholder: 'Email Address'),
                const SizedBox(height: 18),
                _buildInputField(
                    icon: Icons.phone,
                    controller: _phoneController,
                    placeholder: 'Phone',
                    keyboardType: TextInputType.phone),
                const SizedBox(height: 18),
                _buildInputField(
                    icon: Icons.badge_outlined,
                    controller: _addressController,
                    placeholder: 'Address'),
                const SizedBox(height: 18),
                _buildInputField(
                    icon: Icons.person_outline,
                    controller: _usernameController,
                    placeholder: 'Username'),
                const SizedBox(height: 18),
                _buildInputField(
                    icon: Icons.lock,
                    controller: _passwordController,
                    placeholder: 'Password',
                    obscureText: true),
                const SizedBox(height: 18),
                _buildInputField(
                    icon: Icons.lock,
                    controller: _confirmPasswordController,
                    placeholder: 'Confirm Password',
                    obscureText: true),
                const SizedBox(height: 24),

                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _handleSignUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF49A3C9),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                    ),
                    child: const Text('Sign Up',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 20),

                const Text('OR',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white)),
                const SizedBox(height: 10),
                const Text('Login with',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white)),
                const SizedBox(height: 16),

                Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    _socialButton(
      borderRadius: 14,
      child: Image.asset(
        'assets/gg.jpeg',
        width: 26,
        height: 26,
      ),
    ),
    const SizedBox(width: 20),
    _socialButton(
      borderRadius: 30,
      child: const Icon(Icons.facebook,
          color: Color(0xFF1877F2), size: 32),
    ),
  ],
),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required IconData icon,
    required TextEditingController controller,
    required String placeholder,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: const TextStyle(color: Color(0xFF888888)),
              border: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white)),
              focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _socialButton({required double borderRadius, required Widget child}) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(borderRadius)),
      child: Center(child: child),
    );
  }
}