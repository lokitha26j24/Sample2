import 'package:flutter/material.dart';

import '../models/service_item.dart';
import '../utils/validators.dart';
import 'servora_text_field.dart';

class ApplicationFormData {
  const ApplicationFormData({
    required this.applicantName,
    required this.email,
    required this.phone,
    required this.address,
    this.notes = '',
  });

  final String applicantName;
  final String email;
  final String phone;
  final String address;
  final String notes;
}

class ServiceApplicationForm extends StatefulWidget {
  const ServiceApplicationForm({
    super.key,
    required this.service,
    required this.onSubmit,
  });

  final ServiceItem service;
  final Future<void> Function(ApplicationFormData data) onSubmit;

  @override
  State<ServiceApplicationForm> createState() => _ServiceApplicationFormState();
}

class _ServiceApplicationFormState extends State<ServiceApplicationForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await widget.onSubmit(
        ApplicationFormData(
          applicantName: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          address: _addressController.text,
          notes: _notesController.text,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ServoraTextField(
            controller: _nameController,
            label: 'Applicant Full Name',
            prefixIcon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.next,
            validator: (String? value) =>
                Validators.requiredField(value, 'Applicant name'),
          ),
          const SizedBox(height: 14),
          ServoraTextField(
            controller: _emailController,
            label: 'Email',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: Validators.email,
          ),
          const SizedBox(height: 14),
          ServoraTextField(
            controller: _phoneController,
            label: 'Phone',
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: Validators.phone,
          ),
          const SizedBox(height: 14),
          ServoraTextField(
            controller: _addressController,
            label: 'Residential Address',
            prefixIcon: Icons.home_outlined,
            textInputAction: TextInputAction.next,
            validator: (String? value) =>
                Validators.requiredField(value, 'Address'),
          ),
          const SizedBox(height: 14),
          ServoraTextField(
            controller: _notesController,
            label: 'Additional Notes (optional)',
            prefixIcon: Icons.notes_rounded,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _handleSubmit,
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Submit Application'),
          ),
        ],
      ),
    );
  }
}
