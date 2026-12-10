class UpdatePersonRequestDto {
  const UpdatePersonRequestDto({
    required this.name,
    required this.secondName,
    required this.lastName,
    required this.secondLastName,
  });

  final String name;
  final String secondName;
  final String lastName;
  final String secondLastName;

  Map<String, dynamic> toJson() => {
    'name': name,
    'secondName': secondName.isEmpty ? null : secondName,
    'lastName': lastName,
    'secondLastName': secondLastName.isEmpty ? null : secondLastName,
  };
}
