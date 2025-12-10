class WinnerHistory {
  final String contestName;
  final int weekNumber;
  final String winnerUsername;
  final int participantId;
  final String? profileUrl;

  WinnerHistory({
    required this.contestName,
    required this.weekNumber,
    required this.winnerUsername,
    required this.participantId,
    required this.profileUrl,

  });

  factory WinnerHistory.fromJson(Map<String, dynamic> json) {
    return WinnerHistory(
      contestName: json['contest_name'],
      weekNumber: json['week_number'],
      winnerUsername: json['winner_username'],
      participantId: json['participant_id'],
      profileUrl: json['profile_url']
    );
  }
}
