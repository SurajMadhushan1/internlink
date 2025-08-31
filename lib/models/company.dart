import 'package:cloud_firestore/cloud_firestore.dart';

class Company {
  final String id;
  final String ownerUid;
  final String companyName;
  final String companyEmail;
  final String? companyPhone;
  final String? companyLogo;
  final String companyDescription;
  final String companyLocation;
  final String? companyWebsite;
  final String? linkedinProfile;
  final List<String> industries;
  final int employeeCount;
  final bool isApproved;
  final DateTime foundedDate;
  final DateTime createdAt;

  Company({
    required this.id,
    String? ownerUid,
    required this.companyName,
    required this.companyEmail,
    this.companyPhone,
    this.companyLogo,
    required this.companyDescription,
    required this.companyLocation,
    this.companyWebsite,
    this.linkedinProfile,
    required this.industries,
    required this.employeeCount,
    this.isApproved = false,
    required this.foundedDate,
    DateTime? createdAt,
  }) : this.ownerUid = ownerUid ?? id,
       this.createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerUid': ownerUid,
      'companyName': companyName,
      'companyEmail': companyEmail,
      'companyPhone': companyPhone,
      'companyLogo': companyLogo,
      'companyDescription': companyDescription,
      'companyLocation': companyLocation,
      'companyWebsite': companyWebsite,
      'linkedinProfile': linkedinProfile,
      'industries': industries,
      'employeeCount': employeeCount,
      'isApproved': isApproved,
      'foundedDate': foundedDate,
      'createdAt': createdAt,
    };
  }

  factory Company.fromMap(Map<String, dynamic> map, String id) {
    return Company(
      id: id,
      ownerUid: map['ownerUid'],
      companyName: map['companyName'] ?? '',
      companyEmail: map['companyEmail'] ?? '',
      companyPhone: map['companyPhone'],
      companyLogo: map['companyLogo'],
      companyDescription: map['companyDescription'] ?? '',
      companyLocation: map['companyLocation'] ?? '',
      companyWebsite: map['companyWebsite'],
      linkedinProfile: map['linkedinProfile'],
      industries: List<String>.from(map['industries'] ?? []),
      employeeCount: map['employeeCount'] ?? 0,
      isApproved: map['isApproved'] ?? false,
      foundedDate: (map['foundedDate'] as Timestamp).toDate(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}
