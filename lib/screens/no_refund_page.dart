import 'package:flutter/material.dart';

class NoRefundPage extends StatelessWidget {
  const NoRefundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("No Refund Policy"),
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
                      "No Refund Policy",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 61, 135, 195),
                       
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      "This is a sample No Refund Policy.\n\n "

                      "1.All sales are final and no refunds will be \n   issued under any circumstances.\n\n"
                      "2.Their is No refund will be provided we don’t  \n   have to pay other requirements.\n\n"
                      "3.By using this app, you agree to our no  \n   refund policy.\n\n"
                      "4.Their will be No any taken hidden charges  \n   by us .\n\n"
                      "5.If you have  any issues please contact our  \n   support team for assistance.\n\n"
                      "6.The policy is subject to change without  \n   prior notice.\n\n"
                      "7.please read them carefully before  \n   proceeding furher.\n\n"
                      "8.Thank you for understanding our no refund  \n   policy.\n\n",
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
