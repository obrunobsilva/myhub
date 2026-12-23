import 'package:material_ui/material_ui.dart';

import 'package:myhub/domain/expense.dart';
import 'package:myhub/ui/widgets/expenses/expense_tile.dart';

/// [ExpenseTile] que pode ser excluído arrastando para a esquerda.
class DeletableExpenseTile extends StatelessWidget {
  const DeletableExpenseTile({
    super.key,
    required this.expense,
    required this.onDelete,
    this.cardName,
    this.onEdit,
  });

  final Expense expense;
  final VoidCallback onDelete;
  final String? cardName;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey('expense-${expense.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      child: ExpenseTile(
        expense: expense,
        cardName: cardName,
        onEdit: onEdit,
      ),
    );
  }
}
