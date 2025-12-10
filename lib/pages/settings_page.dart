import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_page.dart';
import 'categories_page.dart';
import 'profile_page.dart';
import 'package:contest_app/services/api_service.dart';
import 'contact_us_page.dart';
import 'participants_page.dart';
import 'payment_history_screen.dart';
// import 'payment_history_page.dart';
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int _currentIndex = 4; // Index for Settings

  bool _isDarkMode = false;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationPref();
  }

  Future<void> _loadNotificationPref() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool('notifications_enabled');
    if (saved != null) {
      setState(() => _notificationsEnabled = saved);
    }
  }

  Future<void> _setNotificationsEnabled(bool enabled) async {
    if (enabled) {
      // Request iOS permission via firebase_messaging (alerts, badge, sound)
      final iosSettings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // Also request Android 13+ notification runtime permission via permission_handler
      final notifStatus = await Permission.notification.request();

      final granted = (iosSettings.authorizationStatus == AuthorizationStatus.authorized ||
              iosSettings.authorizationStatus == AuthorizationStatus.provisional) ||
          notifStatus.isGranted;

      if (granted) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('notifications_enabled', true);
        setState(() => _notificationsEnabled = true);
        // Optional: subscribe to a topic or enable FCM listeners here
      } else {
        // user denied — show brief guidance and keep switch off
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Notifications disabled. Open app settings to enable.'),
            ),
          );
        }
        setState(() => _notificationsEnabled = false);
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('notifications_enabled', false);
      setState(() => _notificationsEnabled = false);
      // Optional: unsubscribe from topics or disable FCM handling here
    }
  }

  void _onTabTapped(int index) {
      if (index == _currentIndex) return;
      setState(() => _currentIndex = index);
      switch (index) {
        case 0:
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
          );
          break;
        case 1:
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const CategoriesPage()),
          );
          break;
        case 2:
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ParticipantsPage()),
          );
          break;
        case 3:
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ProfilePage()),
          );
          break;
        case 4:
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const SettingsPage()),
          );
          break;
      }
    }

    Widget _navItem({
      required IconData icon,
      required String label,
      required int index,
    }) {
      final isSelected = _currentIndex == index;
      return GestureDetector(
        onTap: () => _onTabTapped(index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSelected ? const Color.fromARGB(255, 69, 138, 250) : Colors.grey),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color.fromARGB(255, 11, 11, 11) : Colors.grey,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      );
    }

   void _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirm Logout"),
          content: const Text("Are you sure you want to logout?"),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: const Text("Logout"),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final success = await ApiService.logoutUser();
      if (success && context.mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Logout failed. Please try again.")),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 1,
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: width < 360 ? 12 : 20,
          vertical: 20,
        ),
        children: [
          const Text(
            "Preferences",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          ListTile(
            leading: Icon(_isDarkMode ? Icons.dark_mode : Icons.light_mode),
            title: const Text("Dark Mode"),
            trailing: Switch(
              value: _isDarkMode,
              onChanged: (value) {
                setState(() => _isDarkMode = value);
                // Optionally: apply theme change here
              },
            ),
          ),

          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text("Notifications"),
            trailing: Switch(
              value: _notificationsEnabled,
              onChanged: (value) async {
                // handle permission request and update state/prefs
                await _setNotificationsEnabled(value);
              },
            ),
          ),

          const Divider(height: 40),

          const Text(
            "Account",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          
          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: const Text("Payment Details"),
            onTap: () async {
              final parentContext = context;
              showDialog(
                context: parentContext,
                barrierDismissible: false,
                builder: (_) => const Center(child: CircularProgressIndicator()),
              );

              final resp = await ApiService.getPaymentDetails();
              if (parentContext.mounted) Navigator.of(parentContext).pop();

              String accountType = 'vpa';
              String initialAccountName = '';
              String initialAddress = '';
              String initialIfsc = '';
              String initialAccountNumber = '';

              if (resp['status'] == 200) {
                accountType = resp['accountType']?.toString() ?? 'vpa';
                final detail = resp['accountDetail'];
                if (detail is Map) {
                  initialAccountName = (detail['account_name'] ?? detail['accountName'] ?? '')?.toString() ?? '';
                  initialAddress = (detail['account_vpa'] ?? detail['vpa'] ?? detail['address'] ?? '')?.toString() ?? '';
                  initialIfsc = (detail['account_ifsc'] ?? detail['ifsc'] ?? '')?.toString() ?? '';
                  initialAccountNumber = (detail['account_number'] ?? detail['accountNumber'] ?? '')?.toString() ?? '';
                } else if (detail is String) {

                  initialAddress = detail;
                }
              } else {
                // non-200: show message but still allow user to enter details
                if (parentContext.mounted) {
                  final msg = resp['message'] ?? 'Could not load payment details';
                  ScaffoldMessenger.of(parentContext).showSnackBar(SnackBar(content: Text(msg)));
                }
              }

              showDialog(
                context: parentContext,
                builder: (dialogContext) {
                  final _formKey = GlobalKey<FormState>();
                  final addressController = TextEditingController(text: initialAddress);
                  final ifscController = TextEditingController(text: initialIfsc);
                  final accountNumberController = TextEditingController(text: initialAccountNumber);
                  final accountNameController = TextEditingController(text: initialAccountName);
                  bool isLoading = false;
                  String selectedAccountType = accountType;

                  return Dialog(
                    insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: StatefulBuilder(
                      builder: (context, setState) {
                        Future<void> submit() async {
                          if (!_formKey.currentState!.validate()) return;
                          setState(() => isLoading = true);
                          final data = await ApiService.paymentDetails(
                            accountType: selectedAccountType,
                            address: selectedAccountType == 'vpa' ? addressController.text.trim() : null,
                            ifsc: selectedAccountType == 'bank_account' ? ifscController.text.trim() : null,
                            accountNumber: selectedAccountType == 'bank_account' ? accountNumberController.text.trim() : null,
                            acccountName: accountNameController.text.trim(),
                          );
                          setState(() => isLoading = false);
                          if (dialogContext.mounted) Navigator.of(dialogContext).pop();
                          if (parentContext.mounted) {
                            ScaffoldMessenger.of(parentContext).showSnackBar(
                              SnackBar(content: Text(data['message'] ?? 'Payment details saved')),
                            );
                          }
                        }

                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.account_balance_wallet_outlined, size: 22),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      'Add or update payment details',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: const Icon(Icons.close),
                                    onPressed: () => Navigator.of(dialogContext).pop(),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Please provide your payout information. Your winnings will be securely deposited into this account',
                                style: TextStyle(fontSize: 12, color: Colors.black54),
                              ),
                              const SizedBox(height: 14),
                              Form(
                                key: _formKey,
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: RadioListTile<String>(
                                            dense: true,
                                            visualDensity: VisualDensity.compact,
                                            title: const Text('UPI'),
                                            value: 'vpa',
                                            groupValue: selectedAccountType,
                                            onChanged: (v) => setState(() => selectedAccountType = v!),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: RadioListTile<String>(
                                            dense: true,
                                            visualDensity: VisualDensity.compact,
                                            title: const Text('Bank'),
                                            value: 'bank_account',
                                            groupValue: selectedAccountType,
                                            onChanged: (v) => setState(() => selectedAccountType = v!),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    if (selectedAccountType == 'vpa') ...[
                                      TextFormField(
                                        controller: accountNameController,
                                        decoration: const InputDecoration(
                                          labelText: 'Account Name',
                                          prefixIcon: Icon(Icons.supervisor_account_rounded),
                                        ),
                                        keyboardType: TextInputType.text,
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'Enter account Name';
                                          if (v.trim().length < 6) return 'Account Name too short';
                                          return null;
                                        },
                                      ),
                                      TextFormField(
                                        controller: addressController,
                                        decoration: const InputDecoration(
                                          labelText: 'VPA / UPI ID',
                                          hintText: 'e.g. name@bank',
                                          prefixIcon: Icon(Icons.send_to_mobile),
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'VPA is required';
                                          if (!v.contains('@')) return 'Enter a valid VPA';
                                          return null;
                                        },
                                      ),
                                    ],
                                    if (selectedAccountType == 'bank_account') ...[
                                      TextFormField(
                                        controller: accountNameController,
                                        decoration: const InputDecoration(
                                          labelText: 'Account Name',
                                          prefixIcon: Icon(Icons.supervisor_account_rounded),
                                        ),
                                        keyboardType: TextInputType.text,
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'Enter account Name';
                                          if (v.trim().length < 6) return 'Account Name too short';
                                          return null;
                                        },
                                      ),
                                      TextFormField(
                                        controller: ifscController,
                                        decoration: const InputDecoration(
                                          labelText: 'IFSC',
                                          prefixIcon: Icon(Icons.credit_card),
                                        ),
                                        textCapitalization: TextCapitalization.characters,
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'Enter IFSC';
                                          if (v.trim().length != 11) return 'Invalid IFSC code must be 11 characters';
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 8),
                                      TextFormField(
                                        controller: accountNumberController,
                                        decoration: const InputDecoration(
                                          labelText: 'Account Number',
                                          prefixIcon: Icon(Icons.account_circle_outlined),
                                        ),
                                        keyboardType: TextInputType.number,
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) return 'Enter valid account number';
                                          if (v.trim().length <= 6) return 'Account number too short';
                                          return null;
                                        },
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: isLoading ? null : () => Navigator.of(dialogContext).pop(),
                                    child: const Text('Cancel'),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: isLoading ? null : submit,
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    child: isLoading
                                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                        : const Text('Save'),
                                  ),
                                ],
                              )
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            }
          ),

          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text("Payment History"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PaymentHistoryScreen()),
                );
            },
          ),

          ListTile(
            leading: const Icon(Icons.mail),
            title: const Text("Feedback"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactUsPage()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () => _confirmLogout(context),
          ),
        ],
      ),
     bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(
                color: Color.fromARGB(73, 21, 21, 21),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(icon: Icons.home, label: 'Home', index: 0),
              _navItem(icon: Icons.category, label: 'Categories', index: 1),
              _navItem(icon: Icons.leaderboard_sharp, label: 'leaderBoard', index: 2),
              _navItem(icon: Icons.person, label: 'Profile', index: 3),
              _navItem(icon: Icons.account_circle, label: 'Account', index: 4),
            ],
          ),
        ),
      ),
    );
  }
}
