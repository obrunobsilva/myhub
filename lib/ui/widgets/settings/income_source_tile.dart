import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/domain/income_source.dart';

/// Fonte de renda na lista: toque para editar, arraste para a esquerda para excluir.
class IncomeSourceTile extends StatelessWidget {
  const IncomeSourceTile({
    super.key,
    required this.source,
    required this.onEdit,
    required this.onDelete,
  });

  final IncomeSource source;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ObjectKey(source),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      child: ListTile(
        title: Text(source.name),
        trailing: Text(brl.format(source.value)),
        onTap: onEdit,
      ),
    );
  }
}
