import 'package:flutter/material.dart';

import '../utils/app_constants.dart';
import '../widgets/responsive_container.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: ResponsiveContainer(
        maxWidth: 480,
        child: Center(
          child: Text(
            'Sign in to ${AppConstants.appName}',
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
