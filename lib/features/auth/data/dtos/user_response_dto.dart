import '../../domain/entities/user_entity.dart';

class UserResponseDto {
  final String id;
  final String email;
  final String name;
  final String? secondName;
  final String lastName;
  final String? secondLastName;

  const UserResponseDto({
    required this.id,
    required this.email,
    required this.name,
    this.secondName,
    this.lastName = '',
    this.secondLastName,
  });

  factory UserResponseDto.fromJson(Map<String, dynamic> json) => UserResponseDto(
    id: json['id'].toString(),
    email: json['email'] as String,
    name: json['name'] as String,
    secondName: json['secondName'] as String?,
    lastName: json['lastName'] as String? ?? '',
    secondLastName: json['secondLastName'] as String?,
  );

  UserEntity toEntity() => UserEntity(
    id: id,
    email: email,
    name: name,
    secondName: secondName,
    lastName: lastName,
    secondLastName: secondLastName,
  );
}
