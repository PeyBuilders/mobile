class ProductEntity {
  const ProductEntity({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    required this.active,
  });

  final int id;
  final String name;
  final String? description;
  final String? imageUrl;
  final bool active;
}
