import 'package:material_ui/material_ui.dart';
import 'package:myhub/core/currency.dart';
import 'package:myhub/domain/fixed_expense.dart';

/// Gasto fixo na lista: toque para editar, arraste para a esquerda para excluir.
class FixedExpenseTile extends StatelessWidget {
  const FixedExpenseTile({
    super.key,
    required this.expense,
    required this.onEdit,
    required this.onDelete,
  });

  final FixedExpense expense;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      // Chave por instância: evita que um item removido "reapareça" invisível.
      key: ObjectKey(expense),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      child: ListTile(
        title: Text(expense.name),
        trailing: Text(brl.format(expense.value)),
        onTap: onEdit,
      ),
    );
  }
}
