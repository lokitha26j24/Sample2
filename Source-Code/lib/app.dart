import 'package:flutter/material.dart';

import 'data/default_services.dart';
import 'providers/app_provider.dart';
import 'providers/app_scope.dart';
import 'repositories/booking_repository.dart';
import 'repositories/service_repository.dart';
import 'repositories/user_repository.dart';
import 'screens/splash_screen.dart';
import 'services/authentication_service.dart';
import 'services/booking_service.dart';
import 'services/service_catalog_service.dart';
import 'storage/app_database.dart';
import 'storage/local_storage.dart';
import 'storage/session_storage.dart';
import 'theme/app_theme.dart';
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
  AppDatabase? _appDatabase;

  @override
  void initState() {
    super.initState();
    if (widget.provider != null) {
      _provider = widget.provider!;
      _ownsProvider = false;
    } else {
      final storage = InMemoryLocalStorage();
      final appDatabase = AppDatabase();
      _appDatabase = appDatabase;

      final catalogService = ServiceCatalogService(
        LocalServiceRepository(storage),
      );
      final bookingService = BookingService(LocalBookingRepository(storage));
      final authService = AuthenticationService(
        SqliteUserRepository(appDatabase),
        sessionStorage: SqliteSessionStorage(appDatabase),
      );
      _provider = AppProvider(
        catalogService: catalogService,
        bookingService: bookingService,
        authService: authService,
      );
      _ownsProvider = true;
      catalogService.seedIfEmpty(DefaultServices.items).then((_) {
        _provider.initialize();
      });
    }
  }

  @override
  void dispose() {
    if (_ownsProvider) {
      _provider.dispose();
    }
    _appDatabase?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      provider: _provider,
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
