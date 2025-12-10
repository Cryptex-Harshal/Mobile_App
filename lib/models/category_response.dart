// --------------- helper -----------------------
//  created by :- harshal.lonare@cryptexrtechbologies.com3
// purpose :- This is the helper model class for the categories page for show the upcoming , ongoing , history coontest. 

typedef CategoryResponse = ({
  String result,
  int status,
  String message,
  List<Map<String, dynamic>> ongoingCompetitions,
  List<dynamic> upcomingCompetitions,
  List<dynamic> historyOfCompetitions,
  int totalParticipantsCount,
  int totalVoteCount,
  int totalWinnerCount,
});

CategoryResponse parseCategoryResponse(Map<String, dynamic> json) {
  return (
    result: json['result'],
    status: json['status'],
    message: json['message'],
    ongoingCompetitions: List<Map<String, dynamic>>.from(json['ongoing_competitions'] ?? []),
    upcomingCompetitions: List.from(json['upcoming_competitions'] ?? []),
    historyOfCompetitions: List.from(json['history_of_competitions'] ?? []),
    totalParticipantsCount: json['total_participants_count'] ?? 0,
    totalVoteCount: json['total_vote_count'] ?? 0,
    totalWinnerCount: json['total_winner_count'] ?? 0,
  );
}


