import 'package:flutter/widgets.dart';

import 'package:myhub/state/finance_controller.dart';

/// Injeta o [FinanceController] na árvore. Quem chama [of] é reconstruído
/// automaticamente quando o controller notifica mudanças.
class FinanceScope extends InheritedNotifier<FinanceController> {
  const FinanceScope({
    super.key,
    required FinanceController super.notifier,
    required super.child,
  });

  static FinanceController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FinanceScope>();
    assert(scope != null, 'FinanceScope não encontrado na árvore de widgets');
    return scope!.notifier!;
  }
}
