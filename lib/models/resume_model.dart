import 'package:hive/hive.dart';
import 'education_model.dart';
import 'experience_model.dart';

part 'resume_model.g.dart';

@HiveType(typeId: 0)
class ResumeModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String fullName;

  @HiveField(3)
  String email;

  @HiveField(4)
  String phone;

  @HiveField(5)
  String address;

  @HiveField(6)
  EducationModel education;

  @HiveField(7)
  List<String> skills;

  @HiveField(8)
  List<ExperienceModel> experiences;

  @HiveField(9)
  DateTime updatedAt;

  @HiveField(10)
  DateTime createdAt;

  @HiveField(11)
  bool isSynced;

  ResumeModel({
    required this.id,
    required this.title,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.education,
    required this.skills,
    this.experiences = const [],
    required this.updatedAt,
    required this.createdAt,
    this.isSynced = false,
  });

  ResumeModel copyWith({
    String? id,
    String? title,
    String? fullName,
    String? email,
    String? phone,
    String? address,
    EducationModel? education,
    List<String>? skills,
    List<ExperienceModel>? experiences,
    DateTime? updatedAt,
    DateTime? createdAt,
    bool? isSynced,
  }) {
    return ResumeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      education: education ?? this.education,
      skills: skills ?? this.skills,
      experiences: experiences ?? this.experiences,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'address': address,
        'education': education.toJson(),
        'skills': skills,
        'experiences': experiences.map((e) => e.toJson()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'isSynced': isSynced,
      };

  factory ResumeModel.fromJson(Map<String, dynamic> json) => ResumeModel(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        fullName: json['fullName'] ?? '',
        email: json['email'] ?? '',
        phone: json['phone'] ?? '',
        address: json['address'] ?? '',
        education: EducationModel.fromJson(
            json['education'] as Map<String, dynamic>? ?? {}),
        skills: List<String>.from(json['skills'] ?? []),
        experiences: (json['experiences'] as List?)
                ?.map((e) =>
                    ExperienceModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
        createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
        isSynced: json['isSynced'] ?? false,
      );
}
