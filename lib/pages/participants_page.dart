import 'package:http/http.dart' as http;
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:contest_app/services/api_service.dart';
import 'home_page.dart';
import 'categories_page.dart';
import 'profile_page.dart';
import 'settings_page.dart';
import '../models/leaderboard.dart';
import 'winner_history_page.dart';
import 'package:contest_app/utils/server_health_mixin.dart';
import 'package:contest_app/pages/server_maintenance_page.dart';

class ParticipantsPage extends StatefulWidget {
  const ParticipantsPage({super.key});

  @override
  State<ParticipantsPage> createState() => _ParticipantsPageState();
}

class _ParticipantsPageState extends State<ParticipantsPage> with ServerHealthMixin {
  int _currentIndex = 2;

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
          Icon(icon, color: isSelected ? Colors.blueAccent : Colors.grey),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.grey,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopParticipants(List<LeaderboardEntry> topThree) {
    final bgColors = [Colors.amber[100], Colors.grey[300], Colors.brown[200]];
    final medalEmojis = ['🥇', '🥈', '🥉'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(topThree.length, (index) {
        final user = topThree[index];
        return Container(
          width: 100,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: bgColors[index],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundImage: user.profileUrl != null
                    ? NetworkImage(user.profileUrl!)
                    : const AssetImage('assets/profile.png') as ImageProvider,
              ),
              const SizedBox(height: 8),
              Text(
                user.fullName,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${user.totalPoints} pts',
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(height: 6),
              Text(medalEmojis[index], style: const TextStyle(fontSize: 20)),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildParticipantTile(LeaderboardEntry user, int rank) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4FF), // Light blue background
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: user.profileUrl != null
                ? NetworkImage(user.profileUrl!)
                : const AssetImage('assets/profile.png') as ImageProvider,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  '${user.totalPoints} points',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue[100],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '#$rank',
              style: const TextStyle(
                color: Colors.blueAccent,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContestSection(Leaderboard contest) {
    final topThree = contest.leaderboard.take(3).toList();
    final rest = contest.leaderboard.length > 3
        ? contest.leaderboard.sublist(3)
        : [];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FF), // Light soft blue for container
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Contest Title
          Text(
            contest.contestName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),

          // Top 3 Header
          if (topThree.isNotEmpty)
            Text(
              'Top 3 Participants',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),

          const SizedBox(height: 12),
          if (topThree.isNotEmpty) _buildTopParticipants(topThree),

          const SizedBox(height: 24),

          // Other Participants Header
          if (rest.isNotEmpty)
            Text(
              'Other Participants',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: 8),

          // Other Participants List
          ...rest.asMap().entries.map(
            (entry) => _buildParticipantTile(entry.value, entry.key + 4),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // run health check after first frame to avoid navigator-in-build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkServerHealth(context, timeoutSeconds: 3, pingPath: 'health');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Rounded Pill Button Below AppBar
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 16, 8),
            child: Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const WinnerHistoryPage(),
                    ),
                  );
                },
                label: const Text('Winner History'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 79, 142, 252),
                  foregroundColor: const Color.fromARGB(255, 255, 255, 255),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  textStyle: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
          // Leaderboard Content
          Expanded(
            child: FutureBuilder<List<Leaderboard>>(
              future: ApiService.fetchLeaderboard(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  final dynamic err = snapshot.error;
                  debugPrint('Leaderboard API error: $err');

                  final lower = err?.toString().toLowerCase() ?? '';
                  final isConnectivityError = err is ServerMaintenanceException ||
                      err is SocketException ||
                      err is TimeoutException ||
                      err is http.ClientException ||
                      lower.contains('connection refused') ||
                      lower.contains('failed host lookup') ||
                      lower.contains('socketexception');

                  if (isConnectivityError) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const ServerMaintenancePage()),
                      );
                    });
                    return const SizedBox.shrink();
                  }

                  return Center(child: Text('Error loading leaderboard: $err'));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No participants yet'));
                }

                final leaderboards = snapshot.data!;
                return ListView.builder(
                  itemCount: leaderboards.length,
                  itemBuilder: (context, index) =>
                      _buildContestSection(leaderboards[index]),
                );
              },
            ),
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
              _navItem(
                icon: Icons.leaderboard_rounded,
                label: 'Leaderboard',
                index: 2,
              ),
              _navItem(icon: Icons.person, label: 'Profile', index: 3),
              _navItem(icon: Icons.account_circle, label: 'Accounts', index: 4),
            ],
          ),
        ),
      ),
    );
  }
}
