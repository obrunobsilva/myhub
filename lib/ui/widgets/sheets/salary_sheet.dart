import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/widgets/common/app_bottom_sheet.dart';
import 'package:myhub/ui/widgets/common/money_field.dart';

/// Edita a renda fixa (salário).
class SalarySheet extends StatefulWidget {
  const SalarySheet({super.key, required this.initial});

  final double initial;

  static Future<void> show(BuildContext context, double initial) =>
      showAppBottomSheet(context, SalarySheet(initial: initial));

  @override
  State<SalarySheet> createState() => _SalarySheetState();
}

class _SalarySheetState extends State<SalarySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _salary;

  @override
  void initState() {
    super.initState();
    _salary = TextEditingController(
      text: widget.initial > 0 ? brl.format(widget.initial) : '',
    );
  }

  @override
  void dispose() {
    _salary.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FinanceScope.of(context).updateSalary(parseBrl(_salary.text));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Editar renda fixa',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 16),
          MoneyField(
            controller: _salary,
            label: 'Renda fixa mensal',
            required: false,
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: _submit,
            child: const Text('Salvar alterações'),
          ),
        ],
      ),
    );
  }
}
