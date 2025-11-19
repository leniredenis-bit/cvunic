import 'package:json_annotation/json_annotation.dart';

part 'education_model.g.dart';

@JsonSerializable()
class EducationModel {
  final String id;
  final String userId;
  final String institution;
  final String area;
  final String studyType;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isCurrent;
  final String? grade;
  final List<String>? courses;
  final DateTime createdAt;
  final DateTime updatedAt;

  EducationModel({
    required this.id,
    required this.userId,
    required this.institution,
    required this.area,
    required this.studyType,
    required this.startDate,
    this.endDate,
    required this.isCurrent,
    this.grade,
    this.courses,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EducationModel.fromJson(Map<String, dynamic> json) => _$EducationModelFromJson(json);
  Map<String, dynamic> toJson() => _$EducationModelToJson(this);

  EducationModel copyWith({
    String? id,
    String? userId,
    String? institution,
    String? area,
    String? studyType,
    DateTime? startDate,
    DateTime? endDate,
    bool? isCurrent,
    String? grade,
    List<String>? courses,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EducationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      institution: institution ?? this.institution,
      area: area ?? this.area,
      studyType: studyType ?? this.studyType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCurrent: isCurrent ?? this.isCurrent,
      grade: grade ?? this.grade,
      courses: courses ?? this.courses,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
