import 'package:flutter/material.dart';
// import 'package:lottie/lottie.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = Colors.grey.shade100;
    final Color textColor = Colors.grey.shade800;
    final Color buttonColor = Colors.orange.shade700;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 0),
              Text("404 NOT FOUND",style: TextStyle(fontSize: 22,fontWeight: FontWeight.bold,color: textColor,),
                textAlign: TextAlign.center,),
              const SizedBox(height: 05),
              Text("Please Login Again",style: TextStyle(fontSize: 16, color: textColor.withOpacity(0.7)),textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                },
                icon: const Icon(Icons.refresh),
                label: const Text("Try Again"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(08),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
