import 'package:flutter/material.dart';
import 'package:contest_app/services/api_service.dart';
import 'package:contest_app/pages/sent_successfully_page.dart';
class ContactUsPage extends StatefulWidget {
  const ContactUsPage({super.key});

  @override
  State<ContactUsPage> createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final success = await ApiService.sendContactUsMessage(
      _nameController.text,
      _emailController.text,
      _messageController.text,
    );

    setState(() => _isSubmitting = false);

    if (success && context.mounted) {
      Navigator.push(context,MaterialPageRoute(builder: (context) => const SentSuccessfullyPage(),),
    );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to send message. Please try again."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Feedback Page"),
        backgroundColor: const Color.fromARGB(221, 37, 123, 245),
        foregroundColor: const Color.fromARGB(255,255,255,255),
        elevation: 1,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 26),
            const Text(
              "Ask Your quries..!",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
            const SizedBox(height: 16),

            // Contact Info Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color.fromARGB(221, 37, 123, 245),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Column(
                children: const [
                  Text(
                    "Contact Information",
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Say something to start a live chat!",
                    style: TextStyle(color: Colors.white70),
                  ),
                  SizedBox(height: 16),
                  Icon(Icons.phone, color: Colors.white),
                  SizedBox(height: 6),
                  Text("+1800 0022 011", style: TextStyle(color: Colors.white)),
                  SizedBox(height: 16),
                  Icon(Icons.email, color: Colors.white),
                  SizedBox(height: 6),
                  Text("Cryptextechnologies@gmail.com",
                      style: TextStyle(color: Colors.white)),
                  SizedBox(height: 16),
                  Icon(Icons.location_on, color: Colors.white),
                  SizedBox(height: 6),
                  Text(
                    "132 IT park ,\nNagpur",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white),
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.facebook, color: Colors.white),
                      SizedBox(width: 12),
                      Icon(Icons.camera_alt, color: Colors.white),
                      SizedBox(width: 12),
                      Icon(Icons.alternate_email, color: Colors.white),
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Form
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTextField(
                    label: "Full Name",
                    controller: _nameController,
                    icon: Icons.person,
                    keyboardType: TextInputType.name,
                    validator: (value) =>
                        value!.isEmpty ? "Please enter your name" : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    label: "Email Address",
                    controller: _emailController,
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter your email";
                      } else if (!value.contains('@')) {
                        return "Please enter a valid email";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    label: "Message",
                    controller: _messageController,
                    icon: Icons.message,
                    maxLines: 1,
                    validator: (value) =>
                        value!.isEmpty ? "Please enter your message" : null,
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        backgroundColor: const Color.fromARGB(255, 60, 133, 252),
                        elevation: 2,
                      ),
                      child: _isSubmitting
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            )
                          : const Text(
                              "Send Message",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.normal, color: Colors.white),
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

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    required String? Function(String?) validator,
  }) {
     return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.black),
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black54),
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: const UnderlineInputBorder(),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.black, width: 1.5),
        ),
      ),
    );
  }
}
