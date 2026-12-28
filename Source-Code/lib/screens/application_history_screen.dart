import 'package:flutter/material.dart';

import '../models/service_application.dart';
import '../providers/app_scope.dart';
import '../repositories/application_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/responsive_container.dart';

class ApplicationHistoryScreen extends StatefulWidget {
  const ApplicationHistoryScreen({super.key, this.repository});

  final ApplicationRepository? repository;

  @override
  State<ApplicationHistoryScreen> createState() =>
      _ApplicationHistoryScreenState();
}

class _ApplicationHistoryScreenState extends State<ApplicationHistoryScreen> {
  late final ApplicationRepository _repository;
  late Future<List<ServiceApplication>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? InMemoryApplicationRepository();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _historyFuture = _loadHistory();
  }

  Future<List<ServiceApplication>> _loadHistory() async {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    final currentUser = scope?.notifier?.authService.currentUser;
    final all = await _repository.fetchApplications();
    if (currentUser == null) {
      return all;
    }

    final userEmail = currentUser.email.trim().toLowerCase();
    return all
        .where(
          (ServiceApplication a) => a.email.trim().toLowerCase() == userEmail,
        )
        .toList();
  }

  String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Application History')),
      body: SafeArea(
        child: FutureBuilder<List<ServiceApplication>>(
          future: _historyFuture,
          builder:
              (
                BuildContext context,
                AsyncSnapshot<List<ServiceApplication>> snapshot,
              ) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final applications = snapshot.data ?? <ServiceApplication>[];
                if (applications.isEmpty) {
                  return ResponsiveContainer(
                    maxWidth: 540,
                    child: Center(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.history_rounded,
                                size: 48,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No Applications Yet',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Your submitted government service applications will appear here.',
                                style: theme.textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return SingleChildScrollView(
                  child: ResponsiveContainer(
                    maxWidth: 760,
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: applications.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (BuildContext context, int index) {
                        final app = applications[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        app.serviceTitle,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryContainer,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        app.status.name.toUpperCase(),
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              color: AppColors.primary,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Reference: ${app.id}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Submitted: ${_formatDate(app.submittedAt)}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
        ),
      ),
    );
  }
}
