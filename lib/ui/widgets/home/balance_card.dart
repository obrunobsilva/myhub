import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/domain/month_summary.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.summary});

  final MonthSummary summary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final negative = summary.balance < 0;
    // Par fundo/texto do mesmo "container": contraste garantido nos dois temas.
    final background = negative ? scheme.errorContainer : scheme.primaryContainer;
    final foreground = negative ? scheme.onErrorContainer : scheme.onPrimaryContainer;

    return Card(
      color: background,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: foreground),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: double.infinity,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Sobra do mês'),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  brl.format(summary.balance),
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold, color: foreground),
                ),
              ),
              Text('Renda total: ${brl.format(summary.income)}'),
            ]),
          ),
        ),
      ),
    );
  }
}