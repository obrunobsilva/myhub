import 'package:material_ui/material_ui.dart';

import 'package:myhub/domain/retention_policy.dart';
import 'package:myhub/state/finance_controller.dart';
import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/widgets/common/section_header.dart';

/// Escolha (uma só) de por quanto tempo guardar o histórico de gastos.
class RetentionSection extends StatelessWidget {
  const RetentionSection({super.key});

  Future<void> _select(
    BuildContext context,
    FinanceController controller,
    RetentionPolicy policy,
  ) async {
    if (policy == controller.retention) return;

    // Prazo mais curto apaga dados de verdade: confirma antes.
    final count = controller.expiredCountFor(policy);
    if (count > 0) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Apagar histórico antigo?'),
          content: Text(
            '${count == 1 ? '1 gasto de mês anterior será apagado' : '$count gastos de meses anteriores serão apagados'} '
            'agora e isso não pode ser desfeito. Se quiser guardar, exporte um backup antes.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Apagar'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    controller.setRetention(policy);
  }

  @override
  Widget build(BuildContext context) {
    final controller = FinanceScope.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Manter histórico'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            'Por quanto tempo guardar os gastos de meses passados.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        for (final policy in RetentionPolicy.values)
          ListTile(
            title: Text(policy.label),
            subtitle: Text(policy.description),
            trailing: Icon(
              policy == controller.retention
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: policy == controller.retention ? scheme.primary : null,
            ),
            onTap: () => _select(context, controller, policy),
          ),
      ],
    );
  }
}
