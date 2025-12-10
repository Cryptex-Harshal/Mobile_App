class ShowParticipant {
  final String name;
  final String contestName;
  final int likeCount;
  final String? participantImageUrl;

  ShowParticipant({
    required this.name,
    required this.contestName,
    required this.likeCount,
    this.participantImageUrl,
  });

  factory ShowParticipant.fromJson(Map<String, dynamic> json) {
    return ShowParticipant(
      name: json['name'] as String,
      contestName: json['contest_name'] as String,
      likeCount: json['like_count'] as int,
      participantImageUrl: json['participant_image_url'] as String?, // could be null
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'contest_name': contestName,
      'like_count': likeCount,
      'participant_image_url': participantImageUrl,
    };
  }
}
