import '../models/service_item.dart';
import '../repositories/service_repository.dart';

class ServiceCatalogService {
  ServiceCatalogService(this._repository);

  final ServiceRepository _repository;

  Future<List<ServiceItem>> loadServices() => _repository.fetchServices();

  Future<void> seedIfEmpty(List<ServiceItem> defaults) async {
    final existing = await _repository.fetchServices();
    if (existing.isEmpty) {
      await _repository.saveServices(defaults);
    }
  }

  List<ServiceItem> filterServices({
    required List<ServiceItem> services,
    String category = 'All',
    String query = '',
  }) {
    final normalizedQuery = query.trim().toLowerCase();

    return services.where((ServiceItem service) {
      final matchesCategory = category == 'All' || service.category == category;
      if (!matchesCategory) {
        return false;
      }

      if (normalizedQuery.isEmpty) {
        return true;
      }

      return service.title.toLowerCase().contains(normalizedQuery) ||
          service.category.toLowerCase().contains(normalizedQuery) ||
          service.description.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  List<String> extractCategories(List<ServiceItem> services) {
    final categories = <String>{'All'};
    for (final service in services) {
      categories.add(service.category);
    }
    return categories.toList();
  }
}
