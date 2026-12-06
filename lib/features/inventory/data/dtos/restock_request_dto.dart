class RestockRequestDto {
  final int stock;
  const RestockRequestDto({required this.stock});

  Map<String, dynamic> toJson() => {'stock': stock};
}
