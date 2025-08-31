class Internship {
  final String id;
  final String companyId;
  final String title;
  final String description;
  final String location;
  final String duration;
  final String stipend;
  final List<String> skills;
  final DateTime lastDate;
  final DateTime createdAt;

  Internship({
    required this.id,
    required this.companyId,
    required this.title,
    required this.description,
    required this.location,
    required this.duration,
    required this.stipend,
    required this.skills,
    required this.lastDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'companyId': companyId,
      'title': title,
      'description': description,
      'location': location,
      'duration': duration,
      'stipend': stipend,
      'skills': skills,
      'lastDate': lastDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Internship.fromMap(Map<String, dynamic> map, String id) {
    return Internship(
      id: id,
      companyId: map['companyId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      location: map['location'] ?? '',
      duration: map['duration'] ?? '',
      stipend: map['stipend'] ?? '',
      skills: List<String>.from(map['skills'] ?? []),
      lastDate: map['lastDate'] != null 
          ? DateTime.parse(map['lastDate'])
          : DateTime.now(),
      createdAt: map['createdAt'] != null 
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }
}
