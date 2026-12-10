class RegisterRequestDto {
  final String name;
  final String? secondName;
  final String lastName;
  final String? secondLastName;
  final String email;
  final String password;

  const RegisterRequestDto({
    required this.name,
    this.secondName,
    required this.lastName,
    this.secondLastName,
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'secondName': secondName,
    'lastName': lastName,
    'secondLastName': secondLastName,
    'email': email,
    'password': password,
  };
}
