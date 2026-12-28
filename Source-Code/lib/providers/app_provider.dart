import 'package:flutter/foundation.dart';

import '../models/booking.dart';
import '../models/service_item.dart';
import '../repositories/user_repository.dart';
import '../services/authentication_service.dart';
import '../services/booking_service.dart';
import '../services/service_catalog_service.dart';

class AppProvider extends ChangeNotifier {
  AppProvider({
    required ServiceCatalogService catalogService,
    required BookingService bookingService,
    AuthenticationService? authService,
  }) : _catalogService = catalogService,
       _bookingService = bookingService,
       authService =
           authService ?? AuthenticationService(InMemoryUserRepository());

  final ServiceCatalogService _catalogService;
  final BookingService _bookingService;
  final AuthenticationService authService;

  List<ServiceItem> _services = <ServiceItem>[];
  List<Booking> _bookings = <Booking>[];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<ServiceItem> get services => List<ServiceItem>.unmodifiable(_services);
  List<Booking> get bookings => List<Booking>.unmodifiable(_bookings);
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<String> get categories => _catalogService.extractCategories(_services);

  List<ServiceItem> get filteredServices => _catalogService.filterServices(
    services: _services,
    category: _selectedCategory,
    query: _searchQuery,
  );

  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _services = await _catalogService.loadServices();
      _bookings = await _bookingService.loadBookings();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCategory(String category) {
    if (_selectedCategory == category) {
      return;
    }
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> addBooking({
    required String serviceId,
    required String customerName,
    required DateTime scheduledAt,
    String notes = '',
  }) async {
    final booking = await _bookingService.createBooking(
      serviceId: serviceId,
      customerName: customerName,
      scheduledAt: scheduledAt,
      notes: notes,
    );
    _bookings = <Booking>[..._bookings, booking];
    notifyListeners();
  }

  Future<void> cancelBooking(String bookingId) async {
    _bookings = await _bookingService.cancelBooking(bookingId);
    notifyListeners();
  }
}
