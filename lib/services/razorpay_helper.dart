import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayHelper {
  late Razorpay _razorpay;

  void init({
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onError,
    required Function(ExternalWalletResponse) onExternalWallet,
  }) {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, onError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, onExternalWallet);
  }

  void openCheckout({
    required String orderId,
    required double amount,
    required String currency,
    required String userEmail,
    required String userContact,
  }) {
    var options = {
      'key': 'rzp_test_RMEWvNvO2ZtFWL',
      'amount': (amount * 100).toInt(), 
      'currency': currency,
      'name': 'F&B Contest',
      'description': 'Buying Contest Coins',
      'order_id': orderId, 
      'prefill': {
        'contact': userContact,
        'email': userEmail,
      },
      'theme': {"color": "#E91E63"}
    };

    _razorpay.open(options);
  }

  void dispose() {
    _razorpay.clear();
  }
}
