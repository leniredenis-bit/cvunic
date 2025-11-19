import 'package:json_annotation/json_annotation.dart';

part 'skill_model.g.dart';

enum SkillLevel {
  @JsonValue('BEGINNER')
  beginner,
  @JsonValue('INTERMEDIATE')
  intermediate,
  @JsonValue('ADVANCED')
  advanced,
  @JsonValue('EXPERT')
  expert,
}

@JsonSerializable()
class SkillModel {
  final String id;
  final String userId;
  final String name;
  final SkillLevel level;
  final String? category;
  final String? standardName;
  final int endorsements;
  final DateTime createdAt;
  final DateTime updatedAt;

  SkillModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.level,
    this.category,
    this.standardName,
    this.endorsements = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SkillModel.fromJson(Map<String, dynamic> json) => _$SkillModelFromJson(json);
  Map<String, dynamic> toJson() => _$SkillModelToJson(this);

  SkillModel copyWith({
    String? id,
    String? userId,
    String? name,
    SkillLevel? level,
    String? category,
    String? standardName,
    int? endorsements,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SkillModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      level: level ?? this.level,
      category: category ?? this.category,
      standardName: standardName ?? this.standardName,
      endorsements: endorsements ?? this.endorsements,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
