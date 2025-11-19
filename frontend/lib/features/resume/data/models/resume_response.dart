import 'package:json_annotation/json_annotation.dart';

part 'resume_response.g.dart';

@JsonSerializable(explicitToJson: true)
class ResumeResponse {
  final ProfileData profile;
  final List<ExperienceData> experiences;
  final List<EducationData> education;
  final Map<String, List<SkillData>> skills;
  final MetadataData metadata;

  ResumeResponse({
    required this.profile,
    required this.experiences,
    required this.education,
    required this.skills,
    required this.metadata,
  });

  factory ResumeResponse.fromJson(Map<String, dynamic> json) =>
      _$ResumeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ResumeResponseToJson(this);
}

@JsonSerializable()
class ProfileData {
  final String name;
  final String? label;
  final String? image;
  final String? summary;
  final String? phone;
  final String? website;
  final String email;
  final LocationData? location;

  ProfileData({
    required this.name,
    this.label,
    this.image,
    this.summary,
    this.phone,
    this.website,
    required this.email,
    this.location,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) =>
      _$ProfileDataFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileDataToJson(this);
}

@JsonSerializable()
class LocationData {
  final String? city;
  final String? country;

  LocationData({
    this.city,
    this.country,
  });

  factory LocationData.fromJson(Map<String, dynamic> json) =>
      _$LocationDataFromJson(json);

  Map<String, dynamic> toJson() => _$LocationDataToJson(this);

  String get displayLocation {
    if (city != null && country != null) {
      return '$city, $country';
    } else if (city != null) {
      return city!;
    } else if (country != null) {
      return country!;
    }
    return '';
  }
}

@JsonSerializable()
class ExperienceData {
  final String id;
  final String company;
  final String position;
  final String startDate;
  final String? endDate;
  final bool isCurrent;
  final String? description;
  final String? location;

  ExperienceData({
    required this.id,
    required this.company,
    required this.position,
    required this.startDate,
    this.endDate,
    required this.isCurrent,
    this.description,
    this.location,
  });

  factory ExperienceData.fromJson(Map<String, dynamic> json) =>
      _$ExperienceDataFromJson(json);

  Map<String, dynamic> toJson() => _$ExperienceDataToJson(this);

  String get formattedPeriod {
    final start = DateTime.parse(startDate);
    final startStr = '${_monthName(start.month)} ${start.year}';

    if (isCurrent) {
      return '$startStr - Atual';
    }

    if (endDate != null) {
      final end = DateTime.parse(endDate!);
      final endStr = '${_monthName(end.month)} ${end.year}';
      return '$startStr - $endStr';
    }

    return startStr;
  }

  String _monthName(int month) {
    const months = [
      'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
      'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'
    ];
    return months[month - 1];
  }
}

@JsonSerializable()
class EducationData {
  final String id;
  final String studyType;
  final String institution;
  final String area;
  final String startDate;
  final String? endDate;
  final bool isCurrent;
  final String? grade;

  EducationData({
    required this.id,
    required this.studyType,
    required this.institution,
    required this.area,
    required this.startDate,
    this.endDate,
    required this.isCurrent,
    this.grade,
  });

  factory EducationData.fromJson(Map<String, dynamic> json) =>
      _$EducationDataFromJson(json);

  Map<String, dynamic> toJson() => _$EducationDataToJson(this);

  String get formattedPeriod {
    final start = DateTime.parse(startDate);
    final startYear = start.year.toString();

    if (isCurrent) {
      return '$startYear - Cursando';
    }

    if (endDate != null) {
      final end = DateTime.parse(endDate!);
      final endYear = end.year.toString();
      return '$startYear - $endYear';
    }

    return startYear;
  }
}

@JsonSerializable()
class SkillData {
  final String id;
  final String name;
  final String level;
  final String category;
  final int? endorsements;

  SkillData({
    required this.id,
    required this.name,
    required this.level,
    required this.category,
    this.endorsements,
  });

  factory SkillData.fromJson(Map<String, dynamic> json) =>
      _$SkillDataFromJson(json);

  Map<String, dynamic> toJson() => _$SkillDataToJson(this);

  String get levelDisplay {
    switch (level) {
      case 'BEGINNER':
        return 'Iniciante';
      case 'INTERMEDIATE':
        return 'Intermediário';
      case 'ADVANCED':
        return 'Avançado';
      case 'EXPERT':
        return 'Especialista';
      default:
        return level;
    }
  }
}

@JsonSerializable()
class MetadataData {
  final int totalExperiences;
  final int totalEducation;
  final int totalSkills;
  final int skillCategories;
  final String lastUpdated;

  MetadataData({
    required this.totalExperiences,
    required this.totalEducation,
    required this.totalSkills,
    required this.skillCategories,
    required this.lastUpdated,
  });

  factory MetadataData.fromJson(Map<String, dynamic> json) =>
      _$MetadataDataFromJson(json);

  Map<String, dynamic> toJson() => _$MetadataDataToJson(this);
}
