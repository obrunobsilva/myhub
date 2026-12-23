import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/domain/credit_card.dart';
import 'package:myhub/state/finance_controller.dart';
import 'package:myhub/ui/widgets/cards/invoice_item_tile.dart';

/// Cartão com a fatura de um mês: só as parcelas que caem naquele mês.
class CreditCardSection extends StatelessWidget {
  const CreditCardSection({
    super.key,
    required this.card,
    required this.controller,
    required this.month,
  });

  final CreditCard card;
  final FinanceController controller;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final items = controller.invoiceItemsOf(card, month);
    final total = items.fold(0.0, (sum, i) => sum + i.amount);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(card.name, style: textTheme.titleLarge),
            Text('Fecha dia ${card.closingDay} • Vence dia ${card.dueDay}'),
            const Divider(height: 28),
            if (items.isEmpty)
              const Text('Sem gastos neste mês')
            else ...[
              for (final item in items) InvoiceItemTile(item: item),
              const Divider(height: 28),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total da fatura', style: textTheme.titleSmall),
                        Text(
                          'Vence ${DateFormat('dd/MM').format(controller.dueDateOf(card, month))}',
                        ),
                      ],
                    ),
                  ),
                  Text(brl.format(total), style: textTheme.titleLarge),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
