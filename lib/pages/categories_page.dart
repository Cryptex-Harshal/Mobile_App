import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'home_page.dart';
import 'package:image_picker/image_picker.dart';
import 'profile_page.dart';
import 'settings_page.dart';
import 'package:lottie/lottie.dart';
import 'participants_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:contest_app/pages/server_maintenance_page.dart';
import 'package:contest_app/utils/server_health_mixin.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> with ServerHealthMixin, SingleTickerProviderStateMixin {
  CategoryResponse? categoryData;
  bool isLoading = true;
  String? errorMessage;
  late TabController _tabController;
  int _currentIndex = 1;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // perform health check after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkServerHealth(context, timeoutSeconds: 3, pingPath: 'health');
    });
    loadCategoryData();
    _searchController.addListener(_onSearchChanged);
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
        mainAxisAlignment: MainAxisAlignment.center,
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

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _searchQuery = _searchController.text.toLowerCase();
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void loadCategoryData() async {
    try {
      final rawJson = await ApiService.getCategories();
      final parsed = parseCategoryResponse(rawJson);
      if (!mounted) return;
      setState(() {
        categoryData = parsed;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      // Treat connectivity / server-down errors as maintenance and navigate once
      final lower = e.toString().toLowerCase();
      if (e is ServerMaintenanceException ||
          e is SocketException ||
          e is TimeoutException ||
          e is http.ClientException ||
          lower.contains('connection refused') ||
          lower.contains('failed host lookup') ||
          lower.contains('socketexception')) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ServerMaintenancePage()),
          );
        });
        return;
      }

      setState(() {
        errorMessage = 'Error fetching categories: $e';
        isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> filterCompetitions(
    List<Map<String, dynamic>> competitions,
  ) {
    if (_searchQuery.isEmpty) return competitions;

    return competitions.where((comp) {
      final title = (comp['contest_name'] ?? '').toString().toLowerCase();
      final desc = (comp['description'] ?? '').toString().toLowerCase();
      return title.contains(_searchQuery) || desc.contains(_searchQuery);
    }).toList();
  }

  Widget buildCompetitionList(
    List<Map<String, dynamic>> competitions, {
    bool showRegistrationButton = false,
  }) {
    final filtered = filterCompetitions(competitions);

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [Lottie.asset('assets/animations/empty.json',width: 140,height: 150,repeat: true,),
            const SizedBox(height: 16),
            const Text("No competitions available.",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final comp = filtered[index];
        final title = comp['contest_name'] ?? 'Untitled';
        final desc = comp['description'] ?? 'No description available.';
        final startDate = comp['start_date']?.substring(0, 10) ?? 'N/A';
        final endDate = comp['end_date']?.substring(0, 10) ?? 'N/A';

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child: Image.asset(
                  'assets/logo.png',
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 180,
                    color: Colors.grey[200],
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.broken_image,
                      size: 60,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(desc, style: const TextStyle(color: Colors.black54)),
                    const SizedBox(height: 8),
                    Text("Start: $startDate"),
                    Text("End: $endDate"),
                    Text(
                      "Consolation Prizes: ${comp['consolation_count'] ?? 0}",
                    ),
                    Text(
                      "Published: ${comp['is_publish'] == true ? 'Yes' : 'No'}",
                    ),
                    if (showRegistrationButton)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            onPressed: () async {
                              try {
                                final ImagePicker picker = ImagePicker();
                                final XFile? pickedFile = await picker.pickImage(source: ImageSource.camera);

                                if (pickedFile == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please Click picture to Participate'),
                                    ),
                                  );
                                  return;
                                }

                                final prefs =await SharedPreferences.getInstance();
                                final authToken = prefs.getString('auth_token');

                                if (authToken == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'You must be logged in to register',
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                final contestName = comp["contest_name"] ?? '';
                                final title =comp['title'] ??'My Entry';
                                final description =comp[''] ??'This is Discription';
                                final result =
                                    await ApiService.createParticipant(
                                      contestName: contestName,
                                      title: title,
                                      description: description,
                                      imageFile:pickedFile, 
                                      authToken: authToken,
                                    );

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      result['message'] ??
                                          'Created Successfully!',
                                    ),
                                  ),
                                );
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error: $e')),
                                );
                              }
                            },
                            child: const Text('Click to Registration'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    } else if (errorMessage != null) {
      return Center(child: Text(errorMessage!));
    } else if (categoryData != null) {
      return Column(
        children: [
           Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TabBar(
                controller: _tabController,
                indicator: UnderlineTabIndicator(
                  borderSide: BorderSide(
                    width: 3,
                    color: Color.fromARGB(255, 83, 152, 255),
                  ),
                  insets: const EdgeInsets.symmetric(horizontal: 16.0),
                ),
                labelColor: Color.fromARGB(255, 83, 152, 255),
                unselectedLabelColor: Colors.grey.shade600,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 16,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 16,
                ),
                tabs: const [
                  Tab(text: 'Ongoing'),
                  Tab(text: 'Upcoming'),
                  Tab(text: 'History'),
                ],
              ),
            ),
          // Search Field
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(fontSize: 16),
              decoration: InputDecoration(
                hintText: "Search for Competitions...",
                hintStyle: TextStyle(color: Colors.grey.shade500),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                    vertical: 0, horizontal: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none, // remove border line
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(
                      color: const Color.fromARGB(255, 69, 138, 250),
                      width: 1),
                ),
              ),
            ),
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Ongoing
                buildCompetitionList(
                  categoryData!.ongoingCompetitions,
                  showRegistrationButton: true,
                ),
                //  Upcoming
                buildCompetitionList(categoryData!.upcomingCompetitions),

                //  History
                buildCompetitionList(categoryData!.historyOfCompetitions),
              ],
            ),
          ),
        ],
      );
    } else {
      return const Center(child: Text("Unexpected error."));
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
       appBar: AppBar(
        title: const Text("Contests"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 1,
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: _buildContent(),
      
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
