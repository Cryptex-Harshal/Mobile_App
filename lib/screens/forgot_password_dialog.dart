import 'package:flutter/material.dart';
import 'package:contest_app/services/api_service.dart';
import 'forgot_page.dart';

void showForgotPasswordDialog(BuildContext context) {
  final emailController = TextEditingController();

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text("Reset Password"),
        content: TextField(
          controller: emailController,
          decoration: const InputDecoration(labelText: 'Enter your email'),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final email = emailController.text.trim();
              if (email.isEmpty || !email.contains('@')) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please enter a valid email")),
                );
                return;
              }

              Navigator.of(dialogContext).pop(); // close dialog

              try {
                await ApiService.forgotPassword(email);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Reset link sent! Check your email")),
                );
              } catch (e) {
                // fallback page if API fails
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ForgotPage()),
                );
              }
            },
            child: const Text("Submit"),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text("Cancel"),
          ),
        ],
      );
    },
  );
}
