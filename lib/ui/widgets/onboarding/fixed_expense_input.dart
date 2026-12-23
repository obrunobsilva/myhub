import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/core/validators.dart';
import 'package:myhub/domain/fixed_expense.dart';
import 'package:myhub/ui/widgets/common/money_field.dart';

/// Mini formulário para cadastrar um gasto fixo.
class FixedExpenseInput extends StatefulWidget {
  const FixedExpenseInput({super.key, required this.onAdd});

  final ValueChanged<FixedExpense> onAdd;

  @override
  State<FixedExpenseInput> createState() => _FixedExpenseInputState();
}

class _FixedExpenseInputState extends State<FixedExpenseInput> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _value = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _value.dispose();
    super.dispose();
  }

  void _add() {
    if (!_formKey.currentState!.validate()) return;
    widget.onAdd(FixedExpense(name: _name.text.trim(), value: parseBrl(_value.text)));
    _name.clear();
    _value.clear();
    _formKey.currentState!.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(children: [
        TextFormField(
          controller: _name,
          validator: requiredText,
          decoration: const InputDecoration(labelText: 'Nome do gasto'),
        ),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: MoneyField(controller: _value, label: 'Valor')),
          const SizedBox(width: 12),
          IconButton.filled(
            onPressed: _add,
            icon: const Icon(Icons.add),
            tooltip: 'Adicionar gasto fixo',
          ),
        ]),
      ]),
    );
  }
}
