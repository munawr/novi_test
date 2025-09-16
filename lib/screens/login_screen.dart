import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: 390,
        height: 844,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: Colors.white),
        child: Stack(
          children: [
            Positioned(
              left: -12,
              top: -6,
              child: Container(
                width: 413,
                height: 217,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(),
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      top: -13,
                      child: Container(
                        width: 413,
                        height: 254,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/login_image.png'),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Positioned(
              left: 155,
              top: 80,
              child: Container(
                width: 80,
                height: 84,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(),
                child: Image.asset(
                  'assets/logo-main.png',
                  width: 80,
                  height: 84,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            Positioned(
              left: 0,
              top: 217,
              child: Container(width: 390, height: 627, color: Colors.white),
            ),

            Positioned(
              left: 20,
              top: 241,
              child: SizedBox(
                width: 350,
                child: Text(
                  'Login Or Register To Book\nYour Appointments',
                  style: TextStyle(
                    color: const Color(0xFF404040),
                    fontSize: 24,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    height: 1.40,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
            ),

            Positioned(
              left: 20,
              top: 368.98,
              child: Container(
                width: 350,
                height: 50,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 13,
                ),
                clipBehavior: Clip.antiAlias,
                decoration: ShapeDecoration(
                  color: const Color(0x3FD9D9D9),
                  shape: RoundedRectangleBorder(
                    side: BorderSide(
                      width: 0.85,
                      color: Colors.black.withValues(alpha: 0.10),
                    ),
                    borderRadius: BorderRadius.circular(8.53),
                  ),
                ),
                child: TextFormField(
                  controller: _usernameController,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: InputDecoration(
                    hintText: 'Enter your email',
                    hintStyle: TextStyle(
                      color: Colors.black.withValues(alpha: 0.40),
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w300,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
            ),

            Positioned(
              left: 28,
              top: 339,
              child: Text(
                'Email',
                style: TextStyle(
                  color: const Color(0xFF404040),
                  fontSize: 16,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            Positioned(
              left: 20,
              top: 473.98,
              child: Container(
                width: 350,
                height: 50,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 13,
                ),
                clipBehavior: Clip.antiAlias,
                decoration: ShapeDecoration(
                  color: const Color(0x3FD9D9D9),
                  shape: RoundedRectangleBorder(
                    side: BorderSide(
                      width: 0.85,
                      color: Colors.black.withValues(alpha: 0.10),
                    ),
                    borderRadius: BorderRadius.circular(8.53),
                  ),
                ),
                child: TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: InputDecoration(
                    hintText: 'Enter password',
                    hintStyle: TextStyle(
                      color: Colors.black.withValues(alpha: 0.40),
                      fontSize: 14,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w300,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
            ),

            Positioned(
              left: 28,
              top: 444,
              child: Text(
                'Password',
                style: TextStyle(
                  color: const Color(0xFF404040),
                  fontSize: 16,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            Positioned(
              left: 20,
              top: 608,
              child: Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  return GestureDetector(
                    onTap: authProvider.isLoading ? null : _handleLogin,
                    child: Container(
                      width: 350,
                      height: 50,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.52,
                        vertical: 12.78,
                      ),
                      decoration: ShapeDecoration(
                        color: const Color(0xFF006837),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.52),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        spacing: 8.52,
                        children: [
                          authProvider.isLoading
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  'Login',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.17,
                                  ),
                                ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            Positioned(
              left: 20,
              top: 762,
              child: SizedBox(
                width: 350,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text:
                            'By creating or logging into an account you are agreeing with our ',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w300,
                          letterSpacing: 0.12,
                        ),
                      ),
                      TextSpan(
                        text: 'Terms and Conditions',
                        style: TextStyle(
                          color: const Color(0xFF0028FC),
                          fontSize: 12,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.12,
                        ),
                      ),
                      TextSpan(
                        text: ' and ',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w300,
                          letterSpacing: 0.12,
                        ),
                      ),
                      TextSpan(
                        text: 'Privacy Policy.',
                        style: TextStyle(
                          color: const Color(0xFF0028FC),
                          fontSize: 12,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.12,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleLogin() async {
    if (_usernameController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please enter both email and password'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.login(
      _usernameController.text.trim(),
      _passwordController.text.trim(),
    );

    if (mounted) {
      if (success) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Login failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
