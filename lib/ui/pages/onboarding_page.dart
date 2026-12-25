import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/state/finance_controller.dart';
import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/widgets/common/content_width.dart';
import 'package:myhub/ui/widgets/common/money_field.dart';
import 'package:myhub/ui/widgets/common/section_header.dart';
import 'package:myhub/ui/widgets/expenses/fixed_expense_tile.dart';
import 'package:myhub/ui/widgets/settings/income_source_tile.dart';
import 'package:myhub/ui/widgets/sheets/fixed_expense_sheet.dart';
import 'package:myhub/ui/widgets/sheets/income_source_sheet.dart';

/// Cadastro inicial. Gastos fixos e outras fontes de renda são salvos na hora
/// (pelas mesmas telas das Configurações); "Continuar" só grava a renda fixa.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _formKey = GlobalKey<FormState>();
  final _salary = TextEditingController();

  @override
  void dispose() {
    _salary.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FinanceScope.of(context).completeOnboarding(salary: parseBrl(_salary.text));
  }

  void _showUndo(String message, VoidCallback onUndo) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(label: 'Desfazer', onPressed: onUndo),
        ),
      );
  }

  void _deleteFixed(FinanceController controller, int index) {
    final removed = controller.removeFixedExpense(index);
    if (removed == null) return;
    _showUndo(
      '"${removed.expense.name}" excluído',
      () => controller.restoreFixedExpense(removed.expense, removed.index),
    );
  }

  void _deleteSource(FinanceController controller, int index) {
    final removed = controller.removeIncomeSource(index);
    if (removed == null) return;
    _showUndo(
      '"${removed.source.name}" excluída',
      () => controller.restoreIncomeSource(removed.source, removed.index),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = FinanceScope.of(context);
    final fixed = controller.fixedExpenses;
    final sources = controller.incomeSources;

    return Scaffold(
      appBar: AppBar(title: const Text('Bem-vindo ao MyHub')),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.only(top: 20, bottom: 32),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Form(
                key: _formKey,
                child: MoneyField(
                  controller: _salary,
                  label: 'Salário',
                  icon: Icons.payments_outlined,
                  required: false,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const SectionHeader('Outras fontes de renda (opcional)'),
            for (var i = 0; i < sources.length; i++)
              IncomeSourceTile(
                source: sources[i],
                onEdit: () => IncomeSourceSheet.show(
                  context,
                  index: i,
                  initial: sources[i],
                ),
                onDelete: () => _deleteSource(controller, i),
              ),
            ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('Adicionar outra fonte de renda'),
              onTap: () => IncomeSourceSheet.show(context),
            ),
            const SectionHeader('Gastos fixos'),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                'Aluguel, parcela do apartamento, do carro...',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            for (var i = 0; i < fixed.length; i++)
              FixedExpenseTile(
                expense: fixed[i],
                onEdit: () => FixedExpenseSheet.show(
                  context,
                  index: i,
                  initial: fixed[i],
                ),
                onDelete: () => _deleteFixed(controller, i),
              ),
            ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('Adicionar gasto fixo'),
              onTap: () => FixedExpenseSheet.show(context),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _submit,
                child: const Text('Continuar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
