import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_page.dart';
import '../pages/home_page.dart';
import 'package:contest_app/services/api_service.dart';
import 'package:contest_app/pages/server_maintenance_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _logoFade;

  late AnimationController _quoteController;
  late Animation<Offset> _quoteOffset;
  late Animation<double> _quoteFade;

  @override
  void initState() {
    super.initState();
    // Logo fade animation
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(_logoController);
    _logoController.forward();

    // Quote fade + move up animation
    _quoteController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _quoteOffset = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _quoteController, curve: Curves.easeOut),
    );
    _quoteFade = Tween<double>(begin: 0.0, end: 1.0).animate(_quoteController);

    // Start quote animation after a short delay
    Future.delayed(const Duration(milliseconds: 1000), () {
      _quoteController.forward();
    });

    // Navigate after 3 seconds
    Future.delayed(const Duration(seconds: 3), () async {
      if (!mounted) return;

      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString('auth_token');
      final tokenTimestamp = prefs.getInt('token_timestamp');

      if (authToken != null && authToken.isNotEmpty && tokenTimestamp != null) {
        final stored = DateTime.fromMillisecondsSinceEpoch(tokenTimestamp);
        const tokenValidity = Duration(hours: 24);

        if (stored.add(tokenValidity).isAfter(DateTime.now())) {
          // token valid — check server health before entering HomePage
          try {
            // quick timeout so splash doesn't hang too long if server is down
            await ApiService.getHomeIndex().timeout(const Duration(seconds: 6));
            if (!mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
          } catch (e) {
            // server unreachable or API error → show maintenance/error page
            if (!mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ServerMaintenancePage()),
            );
          }
        } else {
          // token expired — remove only auth keys
          await prefs.remove('auth_token');
          await prefs.remove('token_timestamp');
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AuthPage()),
          );
        }
      } else {
        //  No token saved → User not logged in
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AuthPage()),
        );
      }
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _quoteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeTransition(
                opacity: _logoFade,
                child: Image.asset('assets/imag.png', width: 180),
              ),
              const SizedBox(height: 20),
              FadeTransition(
                opacity: _quoteFade,
                child: SlideTransition(
                  position: _quoteOffset,
                  child: const Text(
                    "Welcome to Fashion & Beauty",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.deepPurple,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontFamily: 'Poppins',
                  ),
                ),
                SizedBox(width: 4),
                Text(
                  "",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
