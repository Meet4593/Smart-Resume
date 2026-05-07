import 'package:hive/hive.dart';

part 'education_model.g.dart';

@HiveType(typeId: 1)
class EducationModel extends HiveObject {
  @HiveField(0)
  String college;

  @HiveField(1)
  String degree;

  @HiveField(2)
  String cgpa;

  @HiveField(3)
  String startYear;

  @HiveField(4)
  String endYear;

  EducationModel({
    required this.college,
    required this.degree,
    this.cgpa = '',
    required this.startYear,
    required this.endYear,
  });

  EducationModel copyWith({
    String? college,
    String? degree,
    String? cgpa,
    String? startYear,
    String? endYear,
  }) {
    return EducationModel(
      college: college ?? this.college,
      degree: degree ?? this.degree,
      cgpa: cgpa ?? this.cgpa,
      startYear: startYear ?? this.startYear,
      endYear: endYear ?? this.endYear,
    );
  }

  Map<String, dynamic> toJson() => {
        'college': college,
        'degree': degree,
        'cgpa': cgpa,
        'startYear': startYear,
        'endYear': endYear,
      };

  factory EducationModel.fromJson(Map<String, dynamic> json) => EducationModel(
        college: json['college'] ?? '',
        degree: json['degree'] ?? '',
        cgpa: json['cgpa'] ?? '',
        startYear: json['startYear'] ?? '',
        endYear: json['endYear'] ?? '',
      );

  factory EducationModel.empty() => EducationModel(
        college: '',
        degree: '',
        cgpa: '',
        startYear: '',
        endYear: '',
      );
}
