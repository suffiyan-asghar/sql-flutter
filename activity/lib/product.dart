class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.image,
    required this.rating,
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final String category;
  final String image;
  final double rating;

  factory Product.fromJson(Map<String, dynamic> json) => Product.fromMap({
    ...json,
    'rating': (json['rating'] as Map<String, dynamic>)['rate'],
  });

  factory Product.fromMap(Map<String, Object?> map) => Product(
    id: map['id'] as int,
    title: map['title'] as String,
    description: map['description'] as String,
    price: (map['price'] as num).toDouble(),
    category: map['category'] as String,
    image: map['image'] as String,
    rating: (map['rating'] as num).toDouble(),
  );

  Map<String, Object> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'price': price,
    'category': category,
    'image': image,
    'rating': rating,
  };
}
