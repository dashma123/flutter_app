import 'package:flutter/material.dart';
import 'package:fluttersdk_wind/fluttersdk_wind.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showError('Please enter your email and password');
      return;
    }

    setState(() => _isLoading = true);
    final result = await AuthService.login(email, password);
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      final token = result['data']['token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      _showError(result['message']);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: WDiv(
            className: 'flex flex-col items-center px-8 py-6',
            children: [
              WText('Log In',
                  className: 'text-white text-3xl font-bold text-center align-center'),
              WDiv(className: 'h-2'),
              WText('Log in to continue',
                  className: 'text-gray-400 text-center'),
              WDiv(className: 'h-10'),

              _buildInputField(
                  icon: Icons.email,
                  controller: _emailController,
                  placeholder: 'Email Address'),
              WDiv(className: 'h-6'),

              _buildInputField(
                  icon: Icons.lock,
                  controller: _passwordController,
                  placeholder: 'Password',
                  obscureText: true),
              WDiv(className: 'h-2'),

              WDiv(
                className: 'w-full flex justify-end',
                children: [
                  GestureDetector(
                    onTap: () {},
                    child: WText('Forgot Password?',
                        className: 'text-white'),
                  ),
                ],
              ),
              WDiv(className: 'h-8'),

              SizedBox(
                height: 54,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD700),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Log In',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                ),
              ),
              WDiv(className: 'h-8'),

              WDiv(
                className: 'flex justify-center',
                children: [
                  WText("Don't have an account? ",
                      className: 'text-white'),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/signup'),
                    child: WText('Sign Up',
                        className: 'text-sky-400 font-bold'),
                  ),
                ],
              ),

              WDiv(className: 'h-3'),
              WText('OR', className: 'text-white text-center'),
              WDiv(className: 'h-5'),
              WText('Login with', className: 'text-white text-center'),
              WDiv(className: 'h-5'),

              WDiv(
                className: 'flex justify-center',
                children: [
                  _socialButton(
                    rounded: 'rounded-2xl',
                    child: Image.asset(
                      'assets/gg.jpeg',
                      width: 26,
                      height: 26,
                    ),
                  ),
                  WDiv(className: 'w-5'),
                  _socialButton(
                    rounded: 'rounded-2xl',
                    child: const Icon(
                      Icons.facebook,
                      color: Color(0xFF1877F2),
                      size: 40,
                    ),
                  ),
                ],
              ),
              WDiv(className: 'h-10'),
            ],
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
  }) {
    return WDiv(
      className: 'flex items-center border-b border-white pb-2',
      children: [
        Icon(icon, color: Colors.white, size: 24),
        WDiv(className: 'w-3'),
        Expanded(
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: const TextStyle(color: Color(0xFF888888)),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _socialButton({required String rounded, required Widget child}) {
    return WDiv(
      className: 'w-16 h-16 bg-white $rounded flex items-center justify-center',
      children: [child],
    );
  }
}
