import '../models/service_item.dart';

class DefaultServices {
  DefaultServices._();

  static const List<ServiceItem> items = <ServiceItem>[
    ServiceItem(
      id: 'gov_id_renewal',
      title: 'National ID Renewal',
      category: 'Identity & Records',
      description:
          'Renew your citizen identification card online or in-office.',
      price: 15.0,
      durationMinutes: 20,
      rating: 4.8,
    ),
    ServiceItem(
      id: 'gov_birth_cert',
      title: 'Birth Certificate Copy',
      category: 'Identity & Records',
      description: 'Request a certified copy of an official birth record.',
      price: 10.0,
      durationMinutes: 15,
      rating: 4.7,
    ),
    ServiceItem(
      id: 'gov_driver_license',
      title: 'Driver License Renewal',
      category: 'Licenses & Permits',
      description: 'Schedule renewal and verification for your driver license.',
      price: 35.0,
      durationMinutes: 30,
      rating: 4.6,
    ),
    ServiceItem(
      id: 'gov_business_permit',
      title: 'Business Operating Permit',
      category: 'Licenses & Permits',
      description: 'Apply for or renew a local municipal business permit.',
      price: 50.0,
      durationMinutes: 45,
      rating: 4.5,
    ),
    ServiceItem(
      id: 'gov_property_tax',
      title: 'Property Tax Assessment',
      category: 'Taxes & Billing',
      description: 'Review annual property tax statements and payment options.',
      price: 0.0,
      durationMinutes: 20,
      rating: 4.4,
    ),
    ServiceItem(
      id: 'gov_utility_support',
      title: 'Civic Issue Report',
      category: 'Civic Support',
      description:
          'Report street lighting, sanitation, or road maintenance needs.',
      price: 0.0,
      durationMinutes: 10,
      rating: 4.9,
    ),
  ];
}
