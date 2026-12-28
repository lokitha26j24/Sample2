class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.price,
    required this.durationMinutes,
    this.rating = 4.5,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final double price;
  final int durationMinutes;
  final double rating;

  ServiceItem copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    double? price,
    int? durationMinutes,
    double? rating,
  }) {
    return ServiceItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      rating: rating ?? this.rating,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'category': category,
      'description': description,
      'price': price,
      'durationMinutes': durationMinutes,
      'rating': rating,
    };
  }

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      durationMinutes: json['durationMinutes'] as int,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
    );
  }
}
