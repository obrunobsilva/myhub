import 'package:material_ui/material_ui.dart';

import 'package:myhub/domain/expense.dart';
import 'package:myhub/state/finance_controller.dart';
import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/widgets/common/content_width.dart';
import 'package:myhub/ui/widgets/common/month_pager.dart';
import 'package:myhub/ui/widgets/common/section_header.dart';
import 'package:myhub/ui/widgets/expenses/card_installment_tile.dart';
import 'package:myhub/ui/widgets/expenses/deletable_expense_tile.dart';
import 'package:myhub/ui/widgets/expenses/fixed_expense_tile.dart';
import 'package:myhub/ui/widgets/sheets/add_expense_sheet.dart';
import 'package:myhub/ui/widgets/sheets/fixed_expense_sheet.dart';

class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});

  void _delete(
    BuildContext context,
    FinanceController controller,
    Expense expense,
  ) {
    final removed = controller.removeExpense(expense.id);
    if (removed == null) return;
    final message = expense.isInstallment
        ? 'Compra "${expense.description}" excluída (todas as parcelas)'
        : '"${expense.description}" excluído';
    _showUndo(
      context,
      message,
      () => controller.restoreExpense(removed.expense, removed.index),
    );
  }

  void _deleteFixed(
    BuildContext context,
    FinanceController controller,
    int index,
  ) {
    final removed = controller.removeFixedExpense(index);
    if (removed == null) return;
    _showUndo(
      context,
      '"${removed.expense.name}" excluído',
      () => controller.restoreFixedExpense(removed.expense, removed.index),
    );
  }

  void _showUndo(BuildContext context, String message, VoidCallback onUndo) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(label: 'Desfazer', onPressed: onUndo),
        ),
      );
  }

  Widget _monthList(
    BuildContext context,
    FinanceController controller,
    DateTime month,
  ) {
    final fixed = controller.fixedExpenses;
    final common = controller.commonExpensesIn(month);
    final otherItems = controller.otherInstallmentsIn(month);
    final cardItems = controller.cardItemsIn(month);

    if (fixed.isEmpty &&
        common.isEmpty &&
        otherItems.isEmpty &&
        cardItems.isEmpty) {
      return const Center(child: Text('Nenhum gasto neste mês'));
    }

    return ListView(
      children: [
        // Cada seção só aparece quando tem itens.
        if (fixed.isNotEmpty) ...[
          const SectionHeader('Fixos'),
          for (var i = 0; i < fixed.length; i++)
            FixedExpenseTile(
              expense: fixed[i],
              onEdit: () =>
                  FixedExpenseSheet.show(context, index: i, initial: fixed[i]),
              onDelete: () => _deleteFixed(context, controller, i),
            ),
        ],
        if (common.isNotEmpty) ...[
          const SectionHeader('Variáveis (Dinheiro / Pix)'),
          for (final e in common)
            DeletableExpenseTile(
              expense: e,
              onEdit: () => AddExpenseSheet.show(context, initial: e),
              onDelete: () => _delete(context, controller, e),
            ),
        ],
        if (otherItems.isNotEmpty) ...[
          const SectionHeader('Outros parcelamentos'),
          for (final item in otherItems)
            CardInstallmentTile(
              item: item,
              onEdit: () =>
                  AddExpenseSheet.show(context, initial: item.expense),
              onDelete: () => _delete(context, controller, item.expense),
            ),
        ],
        if (cardItems.isNotEmpty) ...[
          const SectionHeader('Cartão'),
          for (final item in cardItems)
            CardInstallmentTile(
              item: item,
              cardName: controller.cardById(item.expense.cardId!)?.name,
              onEdit: () =>
                  AddExpenseSheet.show(context, initial: item.expense),
              onDelete: () => _delete(context, controller, item.expense),
            ),
        ],
        const SizedBox(height: 80),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = FinanceScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Gastos')),
      body: ContentWidth(
        child: MonthPager(
          builder: (context, month) => _monthList(context, controller, month),
        ),
      ),
    );
  }
}
