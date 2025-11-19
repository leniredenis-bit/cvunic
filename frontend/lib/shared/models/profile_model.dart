import 'package:json_annotation/json_annotation.dart';

part 'profile_model.g.dart';

/// Profile model representing user's professional data
@JsonSerializable()
class ProfileModel {
  final String id;
  final String userId;
  final String name;
  final String? label;
  final String? image;
  final String? summary;
  final String? phone;
  final String? website;
  final Map<String, dynamic>? location;
  final Map<String, dynamic>? preferences;
  final List<dynamic>? profiles;
  final int profileCompleteness;
  final int empregabilityScore;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  ProfileModel({
    required this.id,
    required this.userId,
    required this.name,
    this.label,
    this.image,
    this.summary,
    this.phone,
    this.website,
    this.location,
    this.preferences,
    this.profiles,
    required this.profileCompleteness,
    required this.empregabilityScore,
    required this.createdAt,
    required this.updatedAt,
  });
  
  factory ProfileModel.fromJson(Map<String, dynamic> json) => _$ProfileModelFromJson(json);
  Map<String, dynamic> toJson() => _$ProfileModelToJson(this);
  
  ProfileModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? label,
    String? image,
    String? summary,
    String? phone,
    String? website,
    Map<String, dynamic>? location,
    Map<String, dynamic>? preferences,
    List<dynamic>? profiles,
    int? profileCompleteness,
    int? empregabilityScore,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      label: label ?? this.label,
      image: image ?? this.image,
      summary: summary ?? this.summary,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      location: location ?? this.location,
      preferences: preferences ?? this.preferences,
      profiles: profiles ?? this.profiles,
      profileCompleteness: profileCompleteness ?? this.profileCompleteness,
      empregabilityScore: empregabilityScore ?? this.empregabilityScore,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
