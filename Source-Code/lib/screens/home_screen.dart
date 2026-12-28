import 'package:flutter/material.dart';

import '../data/default_services.dart';
import '../models/service_category.dart';
import '../models/service_item.dart';
import '../providers/app_scope.dart';
import '../theme/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/responsive.dart';
import '../widgets/category_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/service_card.dart';
import 'application_history_screen.dart';
import 'application_tracking_screen.dart';
import 'category_services_screen.dart';
import 'community_screen.dart';
import 'global_search_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'service_details_screen.dart';
import 'welcome_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final provider = AppScope.of(context);
    await provider.authService.logout();
    if (!context.mounted) {
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
      (Route<dynamic> route) => false,
    );
  }

  void _openCategory(BuildContext context, ServiceCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryServicesScreen(category: category),
      ),
    );
  }

  void _showActionMessage(BuildContext context, String label) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$label selected')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = AppScope.of(context);
    final services = provider.filteredServices;
    final categories = provider.categories;
    final currentUser = provider.authService.currentUser;
    final firstName = currentUser?.fullName.trim().split(' ').first;
    final greeting = (firstName != null && firstName.isNotEmpty)
        ? 'Welcome back, $firstName'
        : 'Welcome to ${AppConstants.appName}';
    final isWide = !Responsive.isMobile(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Search Services',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const GlobalSearchScreen(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notifications',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationsScreen(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.forum_outlined),
            tooltip: 'Community',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const CommunityScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Application History',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ApplicationHistoryScreen(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline_rounded),
            tooltip: 'Profile',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.account_balance_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              greeting,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppConstants.appTagline,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Quick Actions'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: QuickActionCard(
                        icon: Icons.event_available_rounded,
                        label: 'Book Service',
                        onTap: () =>
                            _showActionMessage(context, 'Book Service'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: QuickActionCard(
                        icon: Icons.track_changes_rounded,
                        label: 'Track Request',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ApplicationTrackingScreen(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: QuickActionCard(
                        icon: Icons.folder_open_rounded,
                        label: 'Documents',
                        onTap: () => _showActionMessage(context, 'Documents'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: QuickActionCard(
                        icon: Icons.support_agent_rounded,
                        label: 'Help Desk',
                        onTap: () => _showActionMessage(context, 'Help Desk'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Categories'),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 4 : 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 148,
                  ),
                  itemCount: DefaultServices.categories.length,
                  itemBuilder: (BuildContext context, int index) {
                    final category = DefaultServices.categories[index];
                    final count = provider.services
                        .where((s) => s.category == category.title)
                        .length;
                    return CategoryCard(
                      category: category,
                      serviceCount: count,
                      onTap: () => _openCategory(context, category),
                    );
                  },
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((String category) {
                      final selected = provider.selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: selected,
                          onSelected: (_) => provider.setCategory(category),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'Government Services',
                  trailing: Text(
                    '${services.length} available',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 12),
                if (provider.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (services.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'No services loaded yet.',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  )
                else if (isWide)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 210,
                        ),
                    itemCount: services.length,
                    itemBuilder: (BuildContext context, int index) {
                      return _buildServiceCard(context, services[index]);
                    },
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: services.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) {
                      return _buildServiceCard(context, services[index]);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, ServiceItem service) {
    return ServiceCard(
      service: service,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ServiceDetailsScreen(service: service),
        ),
      ),
    );
  }
}
