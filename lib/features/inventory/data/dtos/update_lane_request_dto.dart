class UpdateLaneRequestDto {
  final String productName;
  final double price;
  const UpdateLaneRequestDto({required this.productName, required this.price});

  Map<String, dynamic> toJson() => {'productName': productName, 'price': price};
}
