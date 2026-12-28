import 'package:flutter_test/flutter_test.dart';
import 'package:servora/models/service_item.dart';
import 'package:servora/repositories/service_repository.dart';
import 'package:servora/services/service_catalog_service.dart';
import 'package:servora/storage/local_storage.dart';

void main() {
  const sampleServices = <ServiceItem>[
    ServiceItem(
      id: 's1',
      title: 'Pipe Repair',
      category: 'Plumbing',
      description: 'Fix leaking pipes quickly.',
      price: 60,
      durationMinutes: 45,
    ),
    ServiceItem(
      id: 's2',
      title: 'Deep Cleaning',
      category: 'Cleaning',
      description: 'Full apartment cleaning service.',
      price: 90,
      durationMinutes: 120,
    ),
  ];

  test(
    'seedIfEmpty populates repository and filterServices filters properly',
    () async {
      final storage = InMemoryLocalStorage();
      final repository = LocalServiceRepository(storage);
      final service = ServiceCatalogService(repository);

      await service.seedIfEmpty(sampleServices);
      final loaded = await service.loadServices();
      expect(loaded.length, 2);

      final categories = service.extractCategories(loaded);
      expect(categories, <String>['All', 'Plumbing', 'Cleaning']);

      final plumbing = service.filterServices(
        services: loaded,
        category: 'Plumbing',
      );
      expect(plumbing.length, 1);
      expect(plumbing.first.id, 's1');

      final searched = service.filterServices(
        services: loaded,
        query: 'apartment',
      );
      expect(searched.length, 1);
      expect(searched.first.id, 's2');
    },
  );
}
