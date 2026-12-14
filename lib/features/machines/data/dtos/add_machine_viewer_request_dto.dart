class AddMachineViewerRequestDto {
  const AddMachineViewerRequestDto({required this.email});

  final String email;

  Map<String, dynamic> toJson() => {'email': email};
}
