import 'package:flutter/material.dart';
import 'package:contest_app/services/api_service.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/home_response.dart';
import 'package:intl/intl.dart';
import 'categories_page.dart';
import 'profile_page.dart';
import 'settings_page.dart';
import '../models/competition.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'participants_page.dart';
import 'dart:convert';
import 'package:share_plus/share_plus.dart';
import 'dart:async';
import 'package:contest_app/pages/server_maintenance_page.dart';
import 'dart:io';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<HomeResponse> _homeData;
  bool _maintenanceShown = false;
  String? _userEmail;
  String? _profileImageUrl;
  int _currentIndex = 0;
  int _contestId = 0;
  Set<int> _likedParticipants = {}; 
  bool _ongoingPopupShown = false;

  @override
  void initState() {
    super.initState();
    _loadUserEmail();
    _homeData = ApiService.getHomeIndex();
    _maybeShowOngoingContests();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _maybeShowOngoingContests() async {
    final prefs = await SharedPreferences.getInstance();
    final alreadyClosed = prefs.getBool('ongoing_popup_closed') ?? false;
    if (alreadyClosed) return;

    try {
      final contests = await ApiService.fetchOngoingContests();
      if (!mounted) return;
      if (contests.isNotEmpty && !_ongoingPopupShown) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _showOngoingContestsPopup(contests);
        });
        _ongoingPopupShown = true;
      }
    } catch (e) {
      debugPrint('Error loading ongoing contests: $e');
    }
  }
  
  void _showOngoingContestsPopup(List<Map<String, dynamic>> contests) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black45,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 520),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color.fromARGB(255, 48, 94, 202), Color.fromARGB(255, 67, 118, 229)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.45), blurRadius: 20, offset: Offset(0, 8))],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header: greeting + close
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.emoji_events, color: Colors.white, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${_userEmail ?? 'User'}!',
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Join ongoing contests now and win exciting prizes 🎁',
                              style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('ongoing_popup_closed', true);
                          if (dialogContext.mounted) Navigator.of(dialogContext).pop();
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildBenefitBadge(Icons.star, 'Top Prizes'),
                      _buildBenefitBadge(Icons.group, 'Weekly Events'),
                      _buildBenefitBadge(Icons.trending_up, 'More Participants'),
                    ],
                  ),

                  const SizedBox(height: 12),
                  const Divider(color: Colors.white24, height: 1),

                  const SizedBox(height: 12),

                  // Contest list
                  Expanded(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: contests.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final c = contests[i];
                        final name = (c['contest_name'] ?? 'Untitled') as String;
                        final desc = (c['description'] ?? '') as String;
                        final start = (c['start_date'] ?? '') as String;
                        final end = (c['end_date'] ?? '') as String;

                        return Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // colorful banner
                              Container(
                                height: 100,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          color: Colors.white24,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Icon(Icons.card_giftcard, color: Colors.white, size: 30),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              name,
                                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              desc,
                                              style: const TextStyle(color: Color.fromARGB(200, 235, 245, 255), fontSize: 12),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.white24,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Text('Ongoing', style: TextStyle(color: Colors.white, fontSize: 12)),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                                child: Row(
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(Icons.calendar_today, size: 14, color: Colors.black54),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${formatDate(start)} – ${formatDate(end)}',
                                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: const [
                                            Icon(Icons.emoji_events, size: 18, color: Color(0xFFDAA520)),
                                            SizedBox(width: 6),
                                            Text('Winners get exciting prizes', style: TextStyle(fontSize: 12, color: Colors.black87)),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        Navigator.of(dialogContext).pop();
                                        Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoriesPage()));
                                      },
                                      icon: const Icon(Icons.arrow_forward, size: 18),
                                      label: const Text('Join Now'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color.fromARGB(255, 39, 139, 253),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          )
         );
      },
    );
  }

  // small helper for header badges
  Widget _buildBenefitBadge(IconData icon, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Flexible(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12))),
          ],
        ),
      ),
    );
  }

  Future<void> _loadUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userEmail = prefs.getString('user_email') ?? 'User';
      _profileImageUrl = prefs.getString('user_image_url');
      _contestId = prefs.getInt('contest_id') ?? 0;
    });
  }

String formatDate(String? dateStr) {
  if (dateStr == null) return 'Not available';
  try {
    final date = DateTime.parse(dateStr).toLocal();
    return DateFormat('dd MMM yyyy').format(date);
  } catch (_) {
    return 'Invalid date';
  }
}

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    switch (index) {
      case 0:
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const HomePage()));
        break;
      case 1:
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const CategoriesPage()));
        break;
      case 2:
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const ParticipantsPage()));
        break;
      case 3:
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const ProfilePage()));
        break;
      case 4:
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const SettingsPage()));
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
          Icon(icon,
              color: isSelected
                  ? const Color.fromARGB(255, 69, 138, 250)
                  : Colors.grey),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? const Color.fromARGB(188, 11, 11, 11)
                  : Colors.grey,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleLike(int participantId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final isLiked = _likedParticipants.contains(participantId);

    try {
      final response = await ApiService.likeParticipant(
          participantId, token ?? '', toggle: isLiked ? false : true);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 200) {
          setState(() {
            if (isLiked) {
              _likedParticipants.remove(participantId);
            } else {
              _likedParticipants.add(participantId);
            }
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? 'Error occurred')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update like')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  //  Full screen image viewer
  void _showFullImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.9),
      builder: (context) {
        return GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Stack(
                children: [
                  Center(
                    child: InteractiveViewer(
                      panEnabled: true,
                      minScale: 1,
                      maxScale: 4,
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.broken_image, color: Colors.white, size: 64),
                              SizedBox(height: 8),
                              Text('Failed to load image', style: TextStyle(color: Colors.white)),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    top: 20,
                    right: 20,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white, size: 30),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildParticipantList(List<Participant> participants) {
    if (participants.isEmpty) {
      return const Center(
        child: Text(
          "No participants yet.",
          style: TextStyle(color: Colors.grey, fontSize: 14),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: participants.length,
      itemBuilder: (context, index) {
        final p = participants[index];
        final isLiked = _likedParticipants.contains(p.participantId);

        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color.fromARGB(20, 0, 0, 0),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: (p.profileUrl != null &&
                            p.profileUrl!.isNotEmpty)
                        ? NetworkImage(p.profileUrl!)
                        : const AssetImage('assets/profile.png')
                            as ImageProvider,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p.partUsername,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Icon(Icons.more_vert, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 8),

              // Image (with full-screen support)
              GestureDetector(
                onTap: () {
                  if (p.postImageUrl != null && p.postImageUrl!.isNotEmpty) {
                    _showFullImage(context, p.postImageUrl!);
                  }
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: p.postImageUrl != null
                      ? Image.network(
                          p.postImageUrl!,
                          width: double.infinity,
                          height: 300,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          height: 300,
                          color: Colors.grey[200],
                          child: const Center(
                            child: Icon(Icons.image_not_supported, size: 50),
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 10),
              // Actions (Like + Share)
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _toggleLike(p.participantId!),
                    child: Icon(
                      Icons.thumb_up,
                      color: isLiked
                          ? Colors.red
                          : const Color.fromARGB(255, 185, 182, 182),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${p.likeCount}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(width: 20),
                  IconButton(
                    icon: const Icon(Icons.share_outlined,
                        size: 20, color: Colors.grey),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      if (p.link != null && p.link!.isNotEmpty) {
                        Share.share(p.link!);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('No link available to share')),
                        );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContestList(List<Contest> contests) {
    if (contests.isEmpty) {
      return const Center(
        child: Text(
          "No ongoing contests.",
          style: TextStyle(color: Colors.grey, fontSize: 14),
        ),
      );
    }

    return Column(
      children: contests.map((contest) {
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color.fromARGB(0, 0, 0, 0),
                blurRadius: 12,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                contest.contestName ?? "Untitled Contest",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "📅 ${formatDate(contest.startDate)} - ${formatDate(contest.endDate)}",
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              _buildParticipantList(contest.participants ?? []),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Fashion & Beauty",
          style: GoogleFonts.dancingScript(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 26,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ProfilePage()),
                );
              },
              child: CircleAvatar(
                radius: 18,
                backgroundImage:
                    (_profileImageUrl != null && _profileImageUrl!.isNotEmpty)
                        ? NetworkImage(_profileImageUrl!)
                        : const AssetImage('assets/profile.png')
                            as ImageProvider,
              ),
            ),
          ),
        ],
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            color: Colors.transparent,
          ),
        ),
      ),
      body: FutureBuilder<HomeResponse>(
        future: _homeData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final err = snapshot.error;
            debugPrint('Home API error: $err');
            if (err is ServerMaintenanceException || err is SocketException || err is TimeoutException) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!_maintenanceShown && mounted) {
                  _maintenanceShown = true;
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const ServerMaintenancePage()),
                  );
                }
              });
              return const SizedBox.shrink();
            }
            return Center(child: Text( 'NO Ongoing Contest'));
          }
          final home = snapshot.data!;
          return SingleChildScrollView(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: _buildContestList(home.contests ?? []),
          );
        },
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
          padding:
              const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(icon: Icons.home, label: 'Home', index: 0),
              _navItem(icon: Icons.category, label: 'Categories', index: 1),
              _navItem(
                  icon: Icons.leaderboard_sharp,
                  label: 'leaderBoard',
                  index: 2),
              _navItem(icon: Icons.person, label: 'Profile', index: 3),
              _navItem(icon: Icons.account_circle, label: 'Account', index: 4),
            ],
          ),
        ),
      ),
    );
  }
}
