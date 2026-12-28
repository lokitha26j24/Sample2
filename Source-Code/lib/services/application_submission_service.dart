import 'dart:convert';
import 'dart:math';

import '../models/service_application.dart';
import '../models/service_item.dart';
import '../repositories/application_repository.dart';
import '../storage/local_storage.dart';

class ApplicationSubmissionService {
  ApplicationSubmissionService(
    this._storage, {
    ApplicationRepository? repository,
  }) : _repository = repository;

  static const String _storageKey = 'servora_applications';
  final LocalStorage _storage;
  final ApplicationRepository? _repository;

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

    final now = DateTime.now().toUtc();
    final referenceId = _generateReferenceNumber(now);
    final application = ServiceApplication(
      id: referenceId,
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

    if (_repository != null) {
      await _repository.saveApplication(application);
      return application;
    }

    final existing = await fetchApplications();
    final updated = <ServiceApplication>[application, ...existing];
    await _storage.write(
      _storageKey,
      jsonEncode(updated.map((ServiceApplication a) => a.toJson()).toList()),
    );
    return application;
  }

  Future<List<ServiceApplication>> fetchApplications() async {
    if (_repository != null) {
      return _repository.fetchApplications();
    }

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

  String _generateReferenceNumber(DateTime now) {
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    final rand = Random.secure().nextInt(900000) + 100000;
    return 'SRV-$y$m$d-$rand';
  }
}
