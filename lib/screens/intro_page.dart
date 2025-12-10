import 'package:flutter/material.dart';
import 'login_form.dart';
import 'signup_form.dart';
 
class introPage extends StatefulWidget {
  const introPage({super.key});
 
  @override
  State<introPage> createState() => _AuthPageState();
}
 
class _AuthPageState extends State<introPage> {
  bool showLogin = true;
 
  void toggleForm(bool login) {
    setState(() {
      showLogin = login;
    });
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3E4BD4), Color(0xFF1B1D4E)],
          ),
        ),
        child: Stack(
          children: [
            // Background circles (blobs)
            Positioned(top: 50, left: -40, child: _buildCircle(100, 0.15)),
            Positioned(top: 200, right: 20, child: _buildCircle(60, 0.1)),
            Positioned(bottom: 100, right: -30, child: _buildCircle(120, 0.05)),
            Positioned(bottom: 40, left: 20, child: _buildCircle(50, 0.08)),
 
            // Main content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Spacer(),
                    const Text(
                      "Welcome Back!",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Enter personal details to your employee account",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
 
                    // Animated Form Container
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: showLogin ? const LoginForm() : const SignupForm(),
                    ),
 
                    const Spacer(),
 
                    // Bottom Toggle
                    Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          _buildBottomToggle("Sign in", showLogin, true),
                          _buildBottomToggle("Sign up", !showLogin, false),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
 
  // Circle blob builder
  Widget _buildCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(opacity),
        shape: BoxShape.circle,
      ),
    );
  }
 
  // Bottom Toggle Buttons
  Widget _buildBottomToggle(String text, bool active, bool isLeft) {
    return Expanded(
      child: GestureDetector(
        onTap: () => toggleForm(isLeft),
        child: Container(
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: isLeft
                ? const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    bottomLeft: Radius.circular(30),
                  )
                : const BorderRadius.only(
                    topRight: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              color: active ? Colors.blueAccent : Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
 
 