import 'package:flutter/widgets.dart';

import 'app_provider.dart';

class AppScope extends InheritedNotifier<AppProvider> {
  const AppScope({
    super.key,
    required AppProvider provider,
    required super.child,
  }) : super(notifier: provider);

  static AppProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found in context.');
    return scope!.notifier!;
  }
}
