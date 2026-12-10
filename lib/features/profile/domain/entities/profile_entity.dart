class ProfileEntity {
  const ProfileEntity({
    required this.name,
    this.secondName,
    required this.lastName,
    this.secondLastName,
    required this.email,
  });

  final String name;
  final String? secondName;
  final String lastName;
  final String? secondLastName;
  final String email;

  String get fullName =>
      [name, secondName, lastName, secondLastName].where((p) => p?.isNotEmpty ?? false).join(' ');
}
