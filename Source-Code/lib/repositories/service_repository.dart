import 'dart:convert';

import '../models/service_item.dart';
import '../storage/local_storage.dart';

abstract class ServiceRepository {
  Future<List<ServiceItem>> fetchServices();
  Future<void> saveServices(List<ServiceItem> services);
}

class LocalServiceRepository implements ServiceRepository {
  LocalServiceRepository(this._storage);

  static const String _storageKey = 'servora_services';

  final LocalStorage _storage;

  @override
  Future<List<ServiceItem>> fetchServices() async {
    final raw = await _storage.read(_storageKey);
    if (raw == null || raw.isEmpty) {
      return <ServiceItem>[];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (dynamic item) => ServiceItem.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  @override
  Future<void> saveServices(List<ServiceItem> services) async {
    final encoded = jsonEncode(
      services.map((ServiceItem item) => item.toJson()).toList(),
    );
    await _storage.write(_storageKey, encoded);
  }
}
