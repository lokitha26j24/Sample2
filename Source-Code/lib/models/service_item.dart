class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.price,
    required this.durationMinutes,
    this.rating = 4.5,
    this.iconName = 'account_balance',
    this.eligibility = const <String>[
      'Resident citizen with valid identity proof.',
    ],
    this.requiredDocuments = const <String>[
      'Valid government-issued photo ID.',
      'Proof of current residential address.',
    ],
    this.procedureSteps = const <String>[
      'Fill out the online application form.',
      'Upload or verify required supporting documents.',
      'Submit the application and track status.',
    ],
    this.officialUrl = 'https://www.india.gov.in',
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final double price;
  final int durationMinutes;
  final double rating;
  final String iconName;
  final List<String> eligibility;
  final List<String> requiredDocuments;
  final List<String> procedureSteps;
  final String officialUrl;

  ServiceItem copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    double? price,
    int? durationMinutes,
    double? rating,
    String? iconName,
  }) {
    return ServiceItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      rating: rating ?? this.rating,
      iconName: iconName ?? this.iconName,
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
      'iconName': iconName,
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
      iconName: json['iconName'] as String? ?? 'account_balance',
    );
  }
}
