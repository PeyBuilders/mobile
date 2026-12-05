import '../../domain/entities/user_entity.dart';

class UserResponseDto {
  final String id;
  final String email;
  final String name;

  const UserResponseDto({
    required this.id,
    required this.email,
    required this.name,
  });

  factory UserResponseDto.fromJson(Map<String, dynamic> json) => UserResponseDto(
        id: json['id'].toString(),
        email: json['email'] as String,
        name: json['name'] as String,
      );

  UserEntity toEntity() => UserEntity(id: id, email: email, name: name);
}
