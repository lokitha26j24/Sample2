import 'package:flutter/material.dart';

import '../models/service_application.dart';
import '../models/service_item.dart';
import '../services/application_submission_service.dart';
import '../storage/local_storage.dart';
import '../theme/app_colors.dart';
import '../widgets/responsive_container.dart';
import '../widgets/service_application_form.dart';
import 'application_confirmation_screen.dart';

class ServiceApplicationScreen extends StatefulWidget {
  const ServiceApplicationScreen({
    super.key,
    required this.service,
    this.submissionService,
  });

  final ServiceItem service;
  final ApplicationSubmissionService? submissionService;

  @override
  State<ServiceApplicationScreen> createState() =>
      _ServiceApplicationScreenState();
}

class _ServiceApplicationScreenState extends State<ServiceApplicationScreen> {
  late final ApplicationSubmissionService _submissionService;
  ServiceApplication? _submittedApplication;

  @override
  void initState() {
    super.initState();
    _submissionService =
        widget.submissionService ??
        ApplicationSubmissionService(InMemoryLocalStorage());
  }

  Future<void> _submitApplication(ApplicationFormData data) async {
    final application = await _submissionService.submit(
      service: widget.service,
      applicantName: data.applicantName,
      email: data.email,
      phone: data.phone,
      address: data.address,
      notes: data.notes,
    );

    if (!mounted) {
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ApplicationConfirmationScreen(application: application),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final submitted = _submittedApplication;

    return Scaffold(
      appBar: AppBar(title: Text('Apply: ${widget.service.title}')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 640,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.service.title,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.service.category,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (submitted != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.success.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.success,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Application Submitted',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: AppColors.success,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Reference ID: ${submitted.id}',
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Submitted for ${submitted.applicantName}.',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      )
                    else
                      ServiceApplicationForm(
                        service: widget.service,
                        onSubmit: _submitApplication,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
