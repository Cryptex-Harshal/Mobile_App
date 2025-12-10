class LeaderboardEntry {
  final String fullName;
  final int totalPoints;
  final String? profileUrl;

  LeaderboardEntry({
    required this.fullName,
    required this.totalPoints,
    this.profileUrl,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      fullName: json['full_name'],
      totalPoints: json['total_points'],
      profileUrl: json['profile_url'],
    );
  }
}

class Leaderboard {
  final String contestName;
  final List<LeaderboardEntry> leaderboard;

  Leaderboard({
    required this.contestName,
    required this.leaderboard,
  });

  factory Leaderboard.fromJson(Map<String, dynamic> json) {
    var list = json['leaderboard'] as List;
    List<LeaderboardEntry> entries =
        list.map((e) => LeaderboardEntry.fromJson(e)).toList();

    return Leaderboard(
      contestName: json['contest_name'],
      leaderboard: entries,
    );
  }
}
