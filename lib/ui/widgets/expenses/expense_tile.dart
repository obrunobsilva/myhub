import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/domain/expense.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense, this.cardName});

  final Expense expense;
  final String? cardName;

  String get _subtitle {
    if (expense.isCredit) {
      return '${cardName ?? 'Cartão removido'} • ${expense.installments}x de ${brl.format(expense.installmentValue)}';
    }
    return '${expense.method.label} • ${DateFormat('dd/MM').format(expense.date)}';
  }

  @override
  Widget build(BuildContext context) => ListTile(
        title: Text(expense.description),
        subtitle: Text(_subtitle),
        trailing: Text(brl.format(expense.total)),
      );
}