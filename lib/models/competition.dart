class Competition {
  final String? contestName;
  final String? description;
  final String? startDate;
  final String? endDate;
  final Category? category; // optional model

  Competition({
    this.contestName,
    this.description,
    this.startDate,
    this.endDate,
    this.category,
  });

  factory Competition.fromJson(Map<String, dynamic> json) {
    return Competition(
      contestName: json['contest_name'],
      description: json['description'],
      startDate: json['startDate'],
      endDate: json['endDate'],
      category: json['category'] != null
          ? Category.fromJson(json['category'])
          : null,
    );
  }
}

class Category {
  final String? name;

  Category({this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(name: json['name']);
  }
}
