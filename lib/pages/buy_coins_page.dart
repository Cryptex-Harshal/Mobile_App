import 'package:flutter/material.dart';
import 'profile_page.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../services/razorpay_helper.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BuyCoinsPage extends StatefulWidget {
  const BuyCoinsPage({super.key});

  @override
  State<BuyCoinsPage> createState() => _BuyCoinsPageState();
}

class _BuyCoinsPageState extends State<BuyCoinsPage> {
  final RazorpayHelper _razorpayHelper = RazorpayHelper();

  @override
  void initState() {
    super.initState();
    _razorpayHelper.init(
      onSuccess: _handlePaymentSuccess,
      onError: _handlePaymentError,
      onExternalWallet: _handleExternalWallet,
    );
  }

  Future<void> _createOrderAndPay() async {
    try {
      final order = await ApiService.createOrder(amount: 100, currency: "INR");
      final prefs = await SharedPreferences.getInstance();
      final userEmail = prefs.getString("user_email") ?? "";
      final userPhone = prefs.getString("user_phone") ?? "";

      _razorpayHelper.openCheckout(
        orderId: order['order_id'],
        amount: order['amount'] / 100, // paise → INR
        currency: order['currency'],
        userEmail: userEmail,
        userContact: userPhone,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment Successful: ${response.paymentId}")),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment Failed : ${response.message}")),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("External Wallet: ${response.walletName}")),
    );
  }

  @override
  void dispose() {
    _razorpayHelper.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 16.0, top: 12.0),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, size: 20),
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const ProfilePage()),
                      (route) => false,
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 10),
            Text("BUY COINS",style: GoogleFonts.poppins(fontSize: 22,fontWeight: FontWeight.bold,color: Colors.pink,),
            ),
            
            const SizedBox(height: 20),
            Text("Contest entry requires Contest Coins.",style: GoogleFonts.poppins(fontSize: 14,color: Colors.black87,),
            ),

            const SizedBox(height: 40),
            // Coin Card
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFC107),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "₹100",
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 233, 30, 99),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withOpacity(0.6),
                          blurRadius: 16,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/dollar.png',
                        width: 75,
                        height: 75,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Text(
                    "3 Contest Coins",
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 233, 30, 99),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Text("Note: Contest participation requires Contest Coins. Each contest costs 1 Contest Coin.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(fontSize: 12,color: const Color.fromARGB(221, 255, 10, 10),),
                  ),

                  const SizedBox(height: 30),

                  ElevatedButton(
                    onPressed: _createOrderAndPay,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      "GET COINS",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
