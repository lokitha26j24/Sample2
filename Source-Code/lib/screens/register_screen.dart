import 'package:flutter/material.dart';

import '../utils/app_constants.dart';
import '../widgets/responsive_container.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: ResponsiveContainer(
        maxWidth: 480,
        child: Center(
          child: Text(
            'Create your ${AppConstants.appName} account',
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
