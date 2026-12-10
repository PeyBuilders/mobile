class ProductRequestDto {
  const ProductRequestDto({required this.name, required this.description, required this.imageUrl});

  final String name;
  final String description;
  final String imageUrl;

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description.isEmpty ? null : description,
    'imageUrl': imageUrl.isEmpty ? null : imageUrl,
  };
}
