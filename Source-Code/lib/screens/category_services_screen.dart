import 'package:flutter/material.dart';

import '../models/service_category.dart';
import '../providers/app_scope.dart';
import '../utils/responsive.dart';
import '../widgets/responsive_container.dart';
import '../widgets/service_card.dart';
import 'service_details_screen.dart';

class CategoryServicesScreen extends StatelessWidget {
  const CategoryServicesScreen({super.key, required this.category});

  final ServiceCategory category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = AppScope.of(context);
    final services = provider.services
        .where((s) => s.category == category.title)
        .toList();
    final isWide = !Responsive.isMobile(context);

    return Scaffold(
      appBar: AppBar(title: Text(category.title)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category.description, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 16),
                if (services.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'No services available in this category yet.',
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
                      return ServiceCard(
                        service: services[index],
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ServiceDetailsScreen(service: services[index]),
                          ),
                        ),
                      );
                    },
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: services.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) {
                      return ServiceCard(
                        service: services[index],
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ServiceDetailsScreen(service: services[index]),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
