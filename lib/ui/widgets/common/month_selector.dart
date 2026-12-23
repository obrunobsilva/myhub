import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/date_utils.dart';

/// Mês e ano no centro, com setas para voltar e avançar.
/// Passe `null` em [onPrevious]/[onNext] para desabilitar a seta.
class MonthSelector extends StatelessWidget {
  const MonthSelector({
    super.key,
    required this.month,
    this.onPrevious,
    this.onNext,
  });

  final DateTime month;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Row(
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          tooltip: 'Mês anterior',
          onPressed: onPrevious,
        ),
        Expanded(
          child: Text(
            monthLabel(month),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          tooltip: 'Próximo mês',
          onPressed: onNext,
        ),
      ],
    ),
  );
}
