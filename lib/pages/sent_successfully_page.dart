import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'home_page.dart'; // import your HomePage

class SentSuccessfullyPage extends StatefulWidget {
  const SentSuccessfullyPage({super.key});

  @override
  State<SentSuccessfullyPage> createState() => _SuccessPageState();
}

class _SuccessPageState extends State<SentSuccessfullyPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 5), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset('assets/animations/successfully.json', width: 180, height: 180, repeat: false,),
            const SizedBox(height: 20),
            const Text(
              "Sent Successfully!",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Your message has been delivered.",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
