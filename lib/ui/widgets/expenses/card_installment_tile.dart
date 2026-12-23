import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/domain/invoice_item.dart';

/// Parcela de cartão na lista de gastos do mês (mostra o valor da parcela).
/// Arrastar para a esquerda exclui a compra inteira (todas as parcelas).
class CardInstallmentTile extends StatelessWidget {
  const CardInstallmentTile({
    super.key,
    required this.item,
    required this.onDelete,
    this.cardName,
  });

  final InvoiceItem item;
  final VoidCallback onDelete;
  final String? cardName;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final parcela = item.totalInstallments > 1
        ? 'parcela ${item.installmentNumber}/${item.totalInstallments}'
        : 'à vista';
    return Dismissible(
      key: ValueKey('card-${item.expense.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      child: ListTile(
        title: Text(item.expense.description),
        subtitle: Text('${cardName ?? 'Cartão removido'} • $parcela'),
        trailing: Text(brl.format(item.amount)),
      ),
    );
  }
}
