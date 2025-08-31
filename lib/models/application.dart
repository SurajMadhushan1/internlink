import 'package:cloud_firestore/cloud_firestore.dart';

enum ApplicationStatus {
  submitted,
  viewed,
  shortlisted,
  rejected
}

class Application {
  final String id;
  final String jobId;
  final String companyId;
  final String userId;
  final String resumeUrl;
  final ApplicationStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Application({
    required this.id,
    required this.jobId,
    required this.companyId,
    required this.userId,
    required this.resumeUrl,
    this.status = ApplicationStatus.submitted,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : this.createdAt = createdAt ?? DateTime.now(),
        this.updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'jobId': jobId,
      'companyId': companyId,
      'userId': userId,
      'resumeUrl': resumeUrl,
      'status': status.toString().split('.').last,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory Application.fromMap(Map<String, dynamic> map, String id) {
    return Application(
      id: id,
      jobId: map['jobId'] ?? '',
      companyId: map['companyId'] ?? '',
      userId: map['userId'] ?? '',
      resumeUrl: map['resumeUrl'] ?? '',
      status: ApplicationStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => ApplicationStatus.submitted,
      ),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Application copyWith({
    ApplicationStatus? status,
  }) {
    return Application(
      id: id,
      jobId: jobId,
      companyId: companyId,
      userId: userId,
      resumeUrl: resumeUrl,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
