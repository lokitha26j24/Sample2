import 'dart:convert';

import '../models/service_application.dart';
import '../models/service_item.dart';
import '../storage/local_storage.dart';

class ApplicationSubmissionService {
  ApplicationSubmissionService(this._storage);

  static const String _storageKey = 'servora_applications';
  final LocalStorage _storage;

  Future<ServiceApplication> submit({
    required ServiceItem service,
    required String applicantName,
    required String email,
    required String phone,
    required String address,
    String notes = '',
  }) async {
    if (applicantName.trim().isEmpty ||
        email.trim().isEmpty ||
        phone.trim().isEmpty ||
        address.trim().isEmpty) {
      throw ArgumentError('All required applicant fields must be provided.');
    }

    final existing = await fetchApplications();
    final now = DateTime.now().toUtc();
    final application = ServiceApplication(
      id: 'SRV-${now.millisecondsSinceEpoch}',
      serviceId: service.id,
      serviceTitle: service.title,
      category: service.category,
      applicantName: applicantName.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      address: address.trim(),
      notes: notes.trim(),
      status: ApplicationStatus.submitted,
      submittedAt: now,
    );

    final updated = <ServiceApplication>[application, ...existing];
    await _storage.write(
      _storageKey,
      jsonEncode(updated.map((ServiceApplication a) => a.toJson()).toList()),
    );
    return application;
  }

  Future<List<ServiceApplication>> fetchApplications() async {
    final raw = await _storage.read(_storageKey);
    if (raw == null || raw.isEmpty) {
      return <ServiceApplication>[];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (dynamic item) =>
              ServiceApplication.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }
}
