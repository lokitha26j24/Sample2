import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/service_item.dart';
import '../theme/app_colors.dart';
import '../widgets/responsive_container.dart';
import 'application_guide_screen.dart';
import 'service_application_screen.dart';

class ServiceDetailsScreen extends StatelessWidget {
  const ServiceDetailsScreen({super.key, required this.service});

  final ServiceItem service;

  void _openApplication(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServiceApplicationScreen(service: service),
      ),
    );
  }

  Future<void> _copyOfficialUrl(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: service.officialUrl));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied link: ${service.officialUrl}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(service.title)),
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
                        Text(
                          service.category,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          service.title,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          service.description,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _InfoPill(
                              icon: Icons.payments_outlined,
                              label: service.price == 0
                                  ? 'Free'
                                  : '\$${service.price.toStringAsFixed(2)}',
                            ),
                            const SizedBox(width: 10),
                            _InfoPill(
                              icon: Icons.schedule_rounded,
                              label: '${service.durationMinutes} min',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _DetailSectionCard(
                  title: 'Eligibility',
                  icon: Icons.verified_user_outlined,
                  items: service.eligibility,
                  numbered: false,
                ),
                const SizedBox(height: 16),
                _DetailSectionCard(
                  title: 'Required Documents',
                  icon: Icons.folder_copy_outlined,
                  items: service.requiredDocuments,
                  numbered: false,
                ),
                const SizedBox(height: 16),
                _DetailSectionCard(
                  title: 'Application Procedure',
                  icon: Icons.format_list_numbered_rounded,
                  items: service.procedureSteps,
                  numbered: true,
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.language_rounded,
                      color: AppColors.primary,
                    ),
                    title: const Text('Official Website'),
                    subtitle: Text(service.officialUrl),
                    trailing: IconButton(
                      icon: const Icon(Icons.copy_rounded),
                      tooltip: 'Copy official link',
                      onPressed: () => _copyOfficialUrl(context),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ApplicationGuideScreen(initialService: service),
                    ),
                  ),
                  icon: const Icon(Icons.menu_book_rounded),
                  label: const Text('View Application Guide'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => _openApplication(context),
                  child: const Text('Apply Now'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class _DetailSectionCard extends StatelessWidget {
  const _DetailSectionCard({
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
                  Text(
                    numbered ? '${i + 1}.' : '•',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(items[i], style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
              if (i < items.length - 1) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}
