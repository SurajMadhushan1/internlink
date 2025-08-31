import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final List<String> skills;
  final String? photoUrl;
  final String? resumeUrl;
  final String role;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.skills = const [],
    this.photoUrl,
    this.resumeUrl,
    required this.role,
    DateTime? createdAt,
  }) : this.createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'skills': skills,
      'photoUrl': photoUrl,
      'resumeUrl': resumeUrl,
      'role': role,
      'createdAt': createdAt,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map, String id) {
    return AppUser(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'],
      skills: List<String>.from(map['skills'] ?? []),
      photoUrl: map['photoUrl'],
      resumeUrl: map['resumeUrl'],
      role: map['role'] ?? 'user',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  AppUser copyWith({
    String? name,
    String? phone,
    List<String>? skills,
    String? photoUrl,
    String? resumeUrl,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      skills: skills ?? this.skills,
      photoUrl: photoUrl ?? this.photoUrl,
      resumeUrl: resumeUrl ?? this.resumeUrl,
      role: role,
      createdAt: createdAt,
    );
  }
}
