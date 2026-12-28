import 'package:flutter/material.dart';

import '../models/service_category.dart';
import '../models/service_item.dart';

class DefaultServices {
  DefaultServices._();

  static const List<ServiceCategory> categories = <ServiceCategory>[
    ServiceCategory(
      id: 'identity',
      title: 'Identity Services',
      description: 'Aadhaar, PAN, Voter ID, and verification.',
      icon: Icons.badge_rounded,
    ),
    ServiceCategory(
      id: 'certificates',
      title: 'Certificates',
      description: 'Birth, income, and residency certificates.',
      icon: Icons.description_rounded,
    ),
    ServiceCategory(
      id: 'welfare',
      title: 'Welfare Schemes',
      description: 'Subsidies, grants, and citizen assistance.',
      icon: Icons.volunteer_activism_rounded,
    ),
    ServiceCategory(
      id: 'public',
      title: 'Public Services',
      description: 'Permits, civic reports, and utility support.',
      icon: Icons.account_balance_rounded,
    ),
  ];

  static const List<ServiceItem> items = <ServiceItem>[
    ServiceItem(
      id: 'gov_aadhaar',
      title: 'Aadhaar Card Services',
      category: 'Identity Services',
      description: 'Enroll, update address, or download your Aadhaar card.',
      price: 0.0,
      durationMinutes: 20,
      rating: 4.9,
      iconName: 'badge',
    ),
    ServiceItem(
      id: 'gov_pan',
      title: 'PAN Card Services',
      category: 'Identity Services',
      description: 'Apply for a new PAN card or request profile corrections.',
      price: 12.0,
      durationMinutes: 25,
      rating: 4.8,
      iconName: 'credit_card',
    ),
    ServiceItem(
      id: 'gov_voter_id',
      title: 'Voter ID Services',
      category: 'Identity Services',
      description: 'Register as a voter or update electoral roll details.',
      price: 0.0,
      durationMinutes: 20,
      rating: 4.7,
      iconName: 'how_to_vote',
    ),
    ServiceItem(
      id: 'gov_birth_cert',
      title: 'Birth Certificate Copy',
      category: 'Certificates',
      description: 'Request a certified copy of an official birth record.',
      price: 10.0,
      durationMinutes: 15,
      rating: 4.7,
      iconName: 'description',
    ),
    ServiceItem(
      id: 'gov_income_cert',
      title: 'Income Certificate',
      category: 'Certificates',
      description: 'Apply for an official income verification certificate.',
      price: 5.0,
      durationMinutes: 20,
      rating: 4.6,
      iconName: 'description',
    ),
    ServiceItem(
      id: 'gov_residency_cert',
      title: 'Residency Certificate',
      category: 'Certificates',
      description: 'Obtain proof of local residency for official purposes.',
      price: 8.0,
      durationMinutes: 20,
      rating: 4.6,
      iconName: 'home_work',
    ),
    ServiceItem(
      id: 'gov_welfare_housing',
      title: 'Housing Support Scheme',
      category: 'Welfare Schemes',
      description: 'Apply for municipal housing assistance and subsidies.',
      price: 0.0,
      durationMinutes: 30,
      rating: 4.8,
      iconName: 'volunteer_activism',
    ),
    ServiceItem(
      id: 'gov_welfare_education',
      title: 'Student Grant Application',
      category: 'Welfare Schemes',
      description: 'Submit applications for public education scholarships.',
      price: 0.0,
      durationMinutes: 25,
      rating: 4.7,
      iconName: 'school',
    ),
    ServiceItem(
      id: 'gov_driver_license',
      title: 'Driver License Renewal',
      category: 'Public Services',
      description: 'Schedule renewal and verification for your driver license.',
      price: 35.0,
      durationMinutes: 30,
      rating: 4.6,
      iconName: 'directions_car',
    ),
    ServiceItem(
      id: 'gov_utility_support',
      title: 'Civic Issue Report',
      category: 'Public Services',
      description: 'Report street lighting, sanitation, or road maintenance.',
      price: 0.0,
      durationMinutes: 10,
      rating: 4.9,
      iconName: 'support_agent',
    ),
  ];
}
