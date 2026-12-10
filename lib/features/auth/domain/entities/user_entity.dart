class UserEntity {
  final String id;
  final String email;
  final String name;
  final String? secondName;
  final String lastName;
  final String? secondLastName;

  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    this.secondName,
    this.lastName = '',
    this.secondLastName,
  });
}
