import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

/// User model representing authenticated user data
@JsonSerializable()
class UserModel {
  final String id;
  final String email;
  final String? name;
  final String? slug;
  final String role;
  final bool active;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  UserModel({
    required this.id,
    required this.email,
    this.name,
    this.slug,
    required this.role,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
  });
  
  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);
  
  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? slug,
    String? role,
    bool? active,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      role: role ?? this.role,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Authentication response model
@JsonSerializable()
class AuthResponse {
  final UserModel user;
  final String token;
  final String message;
  
  AuthResponse({
    required this.user,
    required this.token,
    required this.message,
  });
  
  factory AuthResponse.fromJson(Map<String, dynamic> json) => _$AuthResponseFromJson(json);
  Map<String, dynamic> toJson() => _$AuthResponseToJson(this);
}
