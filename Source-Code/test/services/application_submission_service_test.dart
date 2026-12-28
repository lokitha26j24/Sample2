import 'package:flutter_test/flutter_test.dart';
import 'package:servora/data/default_services.dart';
import 'package:servora/models/service_application.dart';
import 'package:servora/services/application_submission_service.dart';
import 'package:servora/storage/local_storage.dart';

void main() {
  test(
    'ApplicationSubmissionService submits and retrieves applications',
    () async {
      final storage = InMemoryLocalStorage();
      final service = ApplicationSubmissionService(storage);
      final item = DefaultServices.items.first;

      final submitted = await service.submit(
        service: item,
        applicantName: 'Alex Citizen',
        email: 'ALEX@example.com',
        phone: '5551234567',
        address: '12 Civic Center Road',
        notes: 'Urgent renewal',
      );

      expect(submitted.id, startsWith('SRV-'));
      expect(submitted.email, 'alex@example.com');
      expect(submitted.status, ApplicationStatus.submitted);

      final loaded = await service.fetchApplications();
      expect(loaded.length, 1);
      expect(loaded.first.id, submitted.id);
      expect(loaded.first.serviceTitle, item.title);
    },
  );
}
