import 'package:flutter/material.dart';
// import 'package:contest_app/pages/home_page.dart';
import 'package:contest_app/pages/server_maintenance_page.dart';
import 'package:contest_app/services/api_service.dart';
import 'login_form.dart';
import 'package:flutter/gestures.dart';
import 'terms_page.dart';
import 'no_refund_page.dart';

class SignupForm extends StatefulWidget {
  const SignupForm({super.key});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  final countryCodeController = TextEditingController();
  final countryController = TextEditingController();
  final stateController = TextEditingController();
  final cityController = TextEditingController();

  // OTP & agreements - made by Harshal.lonare@cryptex
  bool otpSent = false;
  bool otpVerified = false;
  bool agreedTerms = false;
  bool agreedRefund = false;

  // TapGestureRecognizers - Made by Harshal.lonare@cryptex
  late TapGestureRecognizer _termsRecognizer;
  late TapGestureRecognizer _refundRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TermsPage()),
        );
      };
    _refundRecognizer = TapGestureRecognizer()
      ..onTap = () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NoRefundPage()),
        );
      };
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _refundRecognizer.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    otpController.dispose();
    countryCodeController.dispose();
    countryController.dispose();
    stateController.dispose();
    cityController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.blue),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Future<void> sendOtp() async {
    final phone = phoneController.text.trim();
    final countryCode = countryCodeController.text.trim();

    if (countryCode.isEmpty) {
      _showError("Country Code is required before sending OTP.");
      return;
    }
    if (!RegExp(r'^\d{1,4}$').hasMatch(countryCode)){
      _showError("please enter valid country code without + sign ");
      return;
    }
    if (countryCode.length > 2){
      _showError('please enter valid country code');
      return;
    }
    if (countryCode.startsWith('+')){
      _showError("please enter country code without + sign");
      return;
    }
    if (phone.isEmpty) {
      _showError("Phone Number is required before sending OTP.");
      return;
    }
    if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
    _showError("Please enter a valid 10-digit phone number.");
    return;
    }

    try {
      final response = await ApiService.sendOtp(
        phoneNo: "$countryCode$phone", 
      );

      if (response['status'] == 200) {
        setState(() => otpSent = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? "OTP sent")),
        );
      } else {
        _showError(response['message'] ?? "Failed to send OTP");
      }
    } catch (e) {
      _showError("Failed to send OTP");
    }
  }
  Future<void> verifyOtp() async {
    try {
      final response = await ApiService.verifyOtp(
        phoneNo: "${countryCodeController.text.trim()}${phoneController.text.trim()}",
        enteredOtpPin: otpController.text.trim(),
      );
      if (response['status'] == 200) {
        setState(() => otpVerified = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? "OTP verified")),
        );
      } else {
        _showError(response['message'] ?? "OTP verification failed");
      }
    } catch (e) {
      _showError("OTP verification failed");
    }
  }

  Future<void> signUpUser() async {
   
    if (!agreedTerms || !agreedRefund) {
      _showError("Please agree to Terms & No Refund Policy to continue.");
      return;
    }
    if (!otpVerified) {
      _showError("Please verify OTP before signing up.");
      return;
    }
    if (passwordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      _showError("Passwords do not match");
      return;
    }
    if (countryCodeController.text.trim().isEmpty) {
      _showError("Country Code is required.");
        return;
    }

    try {
      final response = await ApiService.signUpUser(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        passwordConfirmation: confirmPasswordController.text.trim(),
        phoneNo: phoneController.text.trim(),
        countryCode: countryCodeController.text.trim(),
        state: stateController.text.trim(),
        city: cityController.text.trim(),
        country: countryController.text.trim(),
      );

      if (response['status'] == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message'] ?? "Signup successful! Please login",
            ),
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginForm()),
        );
      } else {

        String message = 'Signup failed';
        if (response is Map) {
          final dynamic msg = response['message'] ?? response['errors'] ?? response['error'];
          if (msg is String) {
            message = msg;
          } else if (msg is List) {
            message = msg.map((e) => e.toString()).join('\n');
          } else if (msg is Map) {
      
            final firstVal = msg.values.isNotEmpty ? msg.values.first : null;
            message = firstVal?.toString() ?? message;
          } else if (response.containsKey('status') && response.containsKey('body')) {
            message = response['body']?.toString() ?? message;
          } else {
            message = response.toString();
          }
        } else if (response != null) {
          message = response.toString();
        }
        _showError(message);
      }
    } catch (e) {
      if (e.toString().contains("Failed host lookup") ||
          e.toString().contains("Failed to fetch")) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ServerMaintenancePage()),
        );
      } else {
        _showError("Signup failed:");
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    'Sign Up',
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue),
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: emailController,
                  decoration: _inputDecoration('Email *', Icons.email),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  decoration: _inputDecoration('Password *', Icons.lock),
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: confirmPasswordController,
                  decoration:
                      _inputDecoration('Confirm Password', Icons.lock_outline),
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneController,
                  decoration: _inputDecoration('Phone Number *', Icons.phone),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: countryCodeController,
                  decoration: _inputDecoration('Country Code *', Icons.flag),
                ),
                const SizedBox(height: 16),
                  TextField(
                    controller: stateController,
                    decoration: _inputDecoration('State', Icons.map),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: cityController,
                    decoration: _inputDecoration('City', Icons.location_city),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: countryController,
                    decoration: _inputDecoration('Country', Icons.public),
                  ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: sendOtp,
                  icon: const Icon(Icons.message),
                  label: const Text("Send OTP"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                if (otpSent) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: otpController,
                    decoration:
                        _inputDecoration('Enter OTP', Icons.lock_open),
                  ),
                  ElevatedButton.icon(
                    onPressed: verifyOtp,
                    icon: const Icon(Icons.verified_user),
                    label: const Text("Verify OTP"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Checkbox(
                      value: agreedTerms,
                      onChanged: (val) =>
                          setState(() => agreedTerms = val ?? false),
                      fillColor: MaterialStateProperty.all(Colors.blue),
                    ),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          text: 'I agree to ',
                          style: const TextStyle(color: Colors.black),
                          children: [
                            TextSpan(
                              text: 'Terms & Conditions',
                              style: const TextStyle(
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline),
                              recognizer: _termsRecognizer,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Checkbox(
                      value: agreedRefund,
                      onChanged: (val) =>
                          setState(() => agreedRefund = val ?? false),
                      fillColor: MaterialStateProperty.all(Colors.blue),
                    ),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          text: 'I agree to ',
                          style: const TextStyle(color: Colors.black),
                          children: [
                            TextSpan(
                              text: 'No Refund Policy',
                              style: const TextStyle(
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline),
                              recognizer: _refundRecognizer,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: signUpUser,
                  icon: const Icon(Icons.person_add),
                  label: const Text("Sign Up"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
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
