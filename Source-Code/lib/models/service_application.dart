enum ApplicationStatus { submitted, underReview, approved, rejected }

class ServiceApplication {
  const ServiceApplication({
    required this.id,
    required this.serviceId,
    required this.serviceTitle,
    required this.category,
    required this.applicantName,
    required this.email,
    required this.phone,
    required this.address,
    this.notes = '',
    this.status = ApplicationStatus.submitted,
    required this.submittedAt,
  });

  final String id;
  final String serviceId;
  final String serviceTitle;
  final String category;
  final String applicantName;
  final String email;
  final String phone;
  final String address;
  final String notes;
  final ApplicationStatus status;
  final DateTime submittedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'serviceId': serviceId,
      'serviceTitle': serviceTitle,
      'category': category,
      'applicantName': applicantName,
      'email': email,
      'phone': phone,
      'address': address,
      'notes': notes,
      'status': status.name,
      'submittedAt': submittedAt.toIso8601String(),
    };
  }

  factory ServiceApplication.fromJson(Map<String, dynamic> json) {
    return ServiceApplication(
      id: json['id'] as String,
      serviceId: json['serviceId'] as String,
      serviceTitle: json['serviceTitle'] as String,
      category: json['category'] as String,
      applicantName: json['applicantName'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      address: json['address'] as String,
      notes: json['notes'] as String? ?? '',
      status: ApplicationStatus.values.firstWhere(
        (ApplicationStatus s) => s.name == json['status'],
        orElse: () => ApplicationStatus.submitted,
      ),
      submittedAt: DateTime.parse(json['submittedAt'] as String),
    );
  }

  Map<String, Object?> toDbMap() {
    return <String, Object?>{
      'id': id,
      'service_id': serviceId,
      'service_title': serviceTitle,
      'category': category,
      'applicant_name': applicantName,
      'email': email,
      'phone': phone,
      'address': address,
      'notes': notes,
      'status': status.name,
      'submitted_at': submittedAt.toIso8601String(),
    };
  }

  factory ServiceApplication.fromDbMap(Map<String, Object?> map) {
    return ServiceApplication(
      id: map['id'] as String,
      serviceId: map['service_id'] as String,
      serviceTitle: map['service_title'] as String,
      category: map['category'] as String,
      applicantName: map['applicant_name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      address: map['address'] as String,
      notes: map['notes'] as String? ?? '',
      status: ApplicationStatus.values.firstWhere(
        (ApplicationStatus s) => s.name == map['status'],
        orElse: () => ApplicationStatus.submitted,
      ),
      submittedAt: DateTime.parse(map['submitted_at'] as String),
    );
  }
}
