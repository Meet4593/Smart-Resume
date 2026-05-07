import 'package:hive/hive.dart';

part 'experience_model.g.dart';

@HiveType(typeId: 2)
class ExperienceModel extends HiveObject {
  @HiveField(0)
  String company;

  @HiveField(1)
  String role;

  @HiveField(2)
  String duration;

  @HiveField(3)
  String description;

  ExperienceModel({
    required this.company,
    required this.role,
    required this.duration,
    this.description = '',
  });

  ExperienceModel copyWith({
    String? company,
    String? role,
    String? duration,
    String? description,
  }) {
    return ExperienceModel(
      company: company ?? this.company,
      role: role ?? this.role,
      duration: duration ?? this.duration,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() => {
        'company': company,
        'role': role,
        'duration': duration,
        'description': description,
      };

  factory ExperienceModel.fromJson(Map<String, dynamic> json) =>
      ExperienceModel(
        company: json['company'] ?? '',
        role: json['role'] ?? '',
        duration: json['duration'] ?? '',
        description: json['description'] ?? '',
      );

  factory ExperienceModel.empty() => ExperienceModel(
        company: '',
        role: '',
        duration: '',
        description: '',
      );
}
