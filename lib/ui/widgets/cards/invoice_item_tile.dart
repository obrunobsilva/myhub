import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/domain/invoice_item.dart';

/// Uma compra dentro da fatura do mês: descrição, parcela (3/12) e valor da parcela.
class InvoiceItemTile extends StatelessWidget {
  const InvoiceItemTile({super.key, required this.item});

  final InvoiceItem item;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(item.expense.description),
    subtitle: Text(
      item.totalInstallments > 1
          ? 'Parcela ${item.installmentNumber}/${item.totalInstallments}'
          : 'À vista',
    ),
    trailing: Text(brl.format(item.amount)),
  );
}
