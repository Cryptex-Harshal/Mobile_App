
import 'package:flutter/material.dart';
import '../models/payment.dart';
import '../services/api_service.dart';
 
class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}
 
class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  late Future<List<Payment>> _futurePayments;
  @override
  void initState() {
    super.initState();
    _futurePayments = ApiService.fetchPaymentHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      title: const Text('Payment History'),
      backgroundColor: const Color.fromARGB(221, 37, 123, 245),
      foregroundColor: const Color.fromARGB(255, 255, 255, 255)
      ),
      body: FutureBuilder<List<Payment>>(
        future: _futurePayments,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            final payments = snapshot.data!;
            return ListView.builder(
              itemCount: payments.length,
              itemBuilder: (context, index) {
                final p = payments[index];
                return ListTile(
                  title: Text('₹${p.amount.toStringAsFixed(2)} ${p.currency}'),
                  subtitle: Text(
                    'Date: ${p.createdAt.toLocal()}',
                  ),
                  trailing: Text(p.paymentStatus ?? 'Failed'),
                );
              },
            );
          } else {
            return const Center(child: Text('No payment history found.'));
          }
        },
      ),
    );
  }
}

 