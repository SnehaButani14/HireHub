class JobModel {
  final String title;
  final String companyName;
  final String location;
  final String description;
  final String url;

  JobModel({
    required this.title,
    required this.companyName,
    required this.location,
    required this.description,
    required this.url,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      title:       json['title']        as String? ?? 'Untitled Role',
      companyName: json['company_name'] as String? ?? 'Unknown Company',
      location:    json['location']     as String? ?? 'Remote',
      description: json['description']  as String? ?? '',
      url:         json['url']          as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobModel &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          companyName == other.companyName &&
          url == other.url;

  @override
  int get hashCode => title.hashCode ^ companyName.hashCode ^ url.hashCode;
}