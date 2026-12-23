import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';

class TotalExpensesCard extends StatelessWidget {
  const TotalExpensesCard({super.key, required this.total, required this.onTap});

  final double total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.all(20),
          leading: const Icon(Icons.receipt_long),
          title: const Text('Total de gastos'),
          subtitle: const Text('Toque para ver o detalhe'),
          trailing: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(brl.format(total), style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          onTap: onTap,
        ),
      );
}