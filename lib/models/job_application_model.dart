import 'package:hive/hive.dart';

part 'job_application_model.g.dart';

@HiveType(typeId: 3)
class JobApplicationModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String company;

  @HiveField(2)
  String role;

  @HiveField(3)
  DateTime dateApplied;

  @HiveField(4)
  String resumeId;

  @HiveField(5)
  String resumeTitle;

  @HiveField(6)
  String notes;

  @HiveField(7)
  String location;

  @HiveField(8)
  String status;

  @HiveField(9)
  DateTime createdAt;

  @HiveField(10)
  DateTime updatedAt;

  @HiveField(11)
  bool isSynced;

  JobApplicationModel({
    required this.id,
    required this.company,
    required this.role,
    required this.dateApplied,
    required this.resumeId,
    required this.resumeTitle,
    this.notes = '',
    this.location = '',
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
  });

  JobApplicationModel copyWith({
    String? id,
    String? company,
    String? role,
    DateTime? dateApplied,
    String? resumeId,
    String? resumeTitle,
    String? notes,
    String? location,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return JobApplicationModel(
      id: id ?? this.id,
      company: company ?? this.company,
      role: role ?? this.role,
      dateApplied: dateApplied ?? this.dateApplied,
      resumeId: resumeId ?? this.resumeId,
      resumeTitle: resumeTitle ?? this.resumeTitle,
      notes: notes ?? this.notes,
      location: location ?? this.location,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'company': company,
        'role': role,
        'dateApplied': dateApplied.toIso8601String(),
        'resumeId': resumeId,
        'resumeTitle': resumeTitle,
        'notes': notes,
        'location': location,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'isSynced': isSynced,
      };

  factory JobApplicationModel.fromJson(Map<String, dynamic> json) =>
      JobApplicationModel(
        id: json['id'] ?? '',
        company: json['company'] ?? '',
        role: json['role'] ?? '',
        dateApplied:
            DateTime.tryParse(json['dateApplied'] ?? '') ?? DateTime.now(),
        resumeId: json['resumeId'] ?? '',
        resumeTitle: json['resumeTitle'] ?? '',
        notes: json['notes'] ?? '',
        location: json['location'] ?? '',
        status: json['status'] ?? 'Applied',
        createdAt:
            DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
        updatedAt:
            DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
        isSynced: json['isSynced'] ?? false,
      );
}
