class HomeResponse {
  final List<Contest> contests;

  HomeResponse({required this.contests});

  factory HomeResponse.fromJson(Map<String, dynamic> json) {
    var list = json['contests'] as List? ?? [];
    List<Contest> contestsList =
        list.map((i) => Contest.fromJson(i)).toList();
    return HomeResponse(contests: contestsList);
  }
}

class Contest {
  final int contestId;
  final String contestName;
  final String startDate;
  final String endDate;
  final List<Participant> participants;

  Contest({
    required this.contestId,
    required this.contestName,
    required this.startDate,
    required this.endDate,
    required this.participants,
  });

  factory Contest.fromJson(Map<String, dynamic> json) {
    var list = json['participants'] as List? ?? [];
    List<Participant> participantsList =
        list.map((i) => Participant.fromJson(i)).toList();
    return Contest(
      contestId: json['contest_id'],
      contestName: json['contest_name'],
      startDate: json['start_date'] ?? '',
      endDate: json['end_data'] ?? '',
      participants: participantsList,
    );
  }
}

class Participant {
  final int participantId;
  final String partUsername;
  final String? profileUrl;
  final String? postImageUrl;
  final int likeCount;
  final String? link;

  Participant({
    required this.participantId,
    required this.profileUrl,
    required this.partUsername,
    this.postImageUrl,
    required this.likeCount,
    this.link,
  });

  factory Participant.fromJson(Map<String, dynamic> json) {
    return Participant(
      participantId: json['participant_id'] ?? 0,
      profileUrl: json['profile_url'],
      partUsername: json['part_username'] ?? 'Unknown User',
      postImageUrl: json['post_image_url'],
      likeCount: json['like_count'] ?? 0,
      link: json['link'],
    );
  }
}

