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