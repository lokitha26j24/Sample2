import 'package:flutter/material.dart';

import '../data/default_services.dart';
import '../models/service_item.dart';
import '../theme/app_colors.dart';
import '../widgets/responsive_container.dart';
import 'service_application_screen.dart';

class ApplicationGuideScreen extends StatefulWidget {
  const ApplicationGuideScreen({super.key, this.initialService});

  final ServiceItem? initialService;

  @override
  State<ApplicationGuideScreen> createState() => _ApplicationGuideScreenState();
}

class _ApplicationGuideScreenState extends State<ApplicationGuideScreen> {
  late ServiceItem _selectedService;

  @override
  void initState() {
    super.initState();
    _selectedService = widget.initialService ?? DefaultServices.items.first;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Application Guide')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 760,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.menu_book_rounded,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Step-by-Step Service Guide',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<ServiceItem>(
                          initialValue: _selectedService,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Select Service',
                            prefixIcon: Icon(Icons.account_balance_rounded),
                          ),
                          items: DefaultServices.items.map((ServiceItem item) {
                            return DropdownMenuItem<ServiceItem>(
                              value: item,
                              child: Text(
                                item.title,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (ServiceItem? value) {
                            if (value != null) {
                              setState(() {
                                _selectedService = value;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _GuideCard(
                  title: 'Eligibility Requirements',
                  icon: Icons.verified_user_outlined,
                  items: _selectedService.eligibility,
                  numbered: false,
                ),
                const SizedBox(height: 16),
                _GuideCard(
                  title: 'Required Documents',
                  icon: Icons.folder_copy_outlined,
                  items: _selectedService.requiredDocuments,
                  numbered: false,
                ),
                const SizedBox(height: 16),
                _GuideCard(
                  title: 'Step-by-Step Instructions',
                  icon: Icons.format_list_numbered_rounded,
                  items: _selectedService.procedureSteps,
                  numbered: true,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ServiceApplicationScreen(service: _selectedService),
                    ),
                  ),
                  child: const Text('Start Application'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.title,
    required this.icon,
    required this.items,
    required this.numbered,
  });

  final String title;
  final IconData icon;
  final List<String> items;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < items.length; i++) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: numbered
                        ? Text(
                            '${i + 1}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.primary,
                            ),
                          )
                        : const Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: AppColors.primary,
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(items[i], style: theme.textTheme.bodyMedium),
                    ),
                  ),
                ],
              ),
              if (i < items.length - 1) const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}
