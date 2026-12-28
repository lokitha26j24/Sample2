import 'package:flutter/material.dart';

import '../models/service_item.dart';
import '../theme/app_colors.dart';
import '../utils/validators.dart';
import '../widgets/responsive_container.dart';
import '../widgets/servora_text_field.dart';

class ServiceApplicationScreen extends StatefulWidget {
  const ServiceApplicationScreen({super.key, required this.service});

  final ServiceItem service;

  @override
  State<ServiceApplicationScreen> createState() =>
      _ServiceApplicationScreenState();
}

class _ServiceApplicationScreenState extends State<ServiceApplicationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _applicantNameController =
      TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _applicantNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _submitted = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text('Apply: ${widget.service.title}')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 640,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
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
                      ServoraTextField(
                        controller: _applicantNameController,
                        label: 'Applicant Full Name',
                        prefixIcon: Icons.person_outline_rounded,
                        validator: (String? value) =>
                            Validators.requiredField(value, 'Applicant name'),
                      ),
                      const SizedBox(height: 14),
                      ServoraTextField(
                        controller: _notesController,
                        label: 'Additional Notes (optional)',
                        prefixIcon: Icons.notes_rounded,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _submit,
                        child: const Text('Submit Application'),
                      ),
                      if (_submitted) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Application submitted for ${_applicantNameController.text.trim()}.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
