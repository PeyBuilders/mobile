import '../../domain/entities/profile_entity.dart';

class ProfileResponseDto {
  const ProfileResponseDto({
    required this.name,
    this.secondName,
    required this.lastName,
    this.secondLastName,
    required this.email,
  });

  factory ProfileResponseDto.fromJson(Map<String, dynamic> json) => ProfileResponseDto(
    name: json['name'] as String,
    secondName: json['secondName'] as String?,
    lastName: json['lastName'] as String? ?? '',
    secondLastName: json['secondLastName'] as String?,
    email: json['email'] as String,
  );

  final String name;
  final String? secondName;
  final String lastName;
  final String? secondLastName;
  final String email;

  ProfileEntity toEntity() => ProfileEntity(
    name: name,
    secondName: secondName,
    lastName: lastName,
    secondLastName: secondLastName,
    email: email,
  );
}
