import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Terms & Conditions"),
        backgroundColor: const Color.fromARGB(255, 66, 161, 238),
        foregroundColor: const Color.fromARGB(255,255,255,255),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 6,
              shadowColor: Colors.black26,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Terms & Conditions",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 50, 153, 236),
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      "This is a sample Terms & Conditions page.\n"
                      "By using this app, you agree to our terms and policies\n\n"
                      "1.please read them carefully before proceeding further.\n\n"
                      "2.we reserver the right to update or modify these terms at any time without prior notice.\n\n"
                      "3.Your continued use of the app after any changes constitutes your acceptance of the new terms.\n\n"
                      "4.if you have any questions or concerns about our terms and conditions please contact our support teams for assistance.\n\n"
                      "5.thank you for using our app and complying with our terms and conditions.\n\n"
                      "6.All users must be at least 18 years old to user the app.\n\n"
                      "7.users are responsible for maintaining the confidentiality of their account information.\n\n"
                      "8.users agree not to use the app for any illegal or unauthorized purposes.\n\n"
                      "9.we are not affiliated with any third-party services or products mentioned in the app.\n\n",
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
