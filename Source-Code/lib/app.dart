import 'package:flutter/material.dart';

import 'providers/app_provider.dart';
import 'providers/app_scope.dart';
import 'repositories/booking_repository.dart';
import 'repositories/service_repository.dart';
import 'screens/home_screen.dart';
import 'services/booking_service.dart';
import 'services/service_catalog_service.dart';
import 'storage/local_storage.dart';
import 'utils/app_constants.dart';

class ServoraApp extends StatefulWidget {
  const ServoraApp({super.key, this.provider});

  final AppProvider? provider;

  @override
  State<ServoraApp> createState() => _ServoraAppState();
}

class _ServoraAppState extends State<ServoraApp> {
  late final AppProvider _provider;
  late final bool _ownsProvider;

  @override
  void initState() {
    super.initState();
    if (widget.provider != null) {
      _provider = widget.provider!;
      _ownsProvider = false;
    } else {
      final storage = InMemoryLocalStorage();
      final catalogService = ServiceCatalogService(
        LocalServiceRepository(storage),
      );
      final bookingService = BookingService(LocalBookingRepository(storage));
      _provider = AppProvider(
        catalogService: catalogService,
        bookingService: bookingService,
      );
      _ownsProvider = true;
      _provider.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsProvider) {
      _provider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      provider: _provider,
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
