import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/core/validators.dart';
import 'package:myhub/domain/fixed_expense.dart';
import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/widgets/common/app_bottom_sheet.dart';
import 'package:myhub/ui/widgets/common/money_field.dart';

/// Formulário para criar ou editar um gasto fixo.
/// Sem [index] é um gasto novo; com [index] edita o gasto [initial].
class FixedExpenseSheet extends StatefulWidget {
  const FixedExpenseSheet({super.key, this.index, this.initial});

  final int? index;
  final FixedExpense? initial;

  static Future<void> show(BuildContext context, {int? index, FixedExpense? initial}) =>
      showAppBottomSheet(context, FixedExpenseSheet(index: index, initial: initial));

  @override
  State<FixedExpenseSheet> createState() => _FixedExpenseSheetState();
}

class _FixedExpenseSheetState extends State<FixedExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _value;

  bool get _isEditing => widget.index != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initial?.name ?? '');
    _value = TextEditingController(
      text: widget.initial == null ? '' : brl.format(widget.initial!.value),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _value.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final controller = FinanceScope.of(context);
    final value = parseBrl(_value.text);
    if (_isEditing) {
      controller.updateFixedExpense(widget.index!, name: _name.text, value: value);
    } else {
      controller.addFixedExpense(name: _name.text, value: value);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            _isEditing ? 'Editar gasto fixo' : 'Novo gasto fixo',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _name,
          validator: requiredText,
          decoration: const InputDecoration(labelText: 'Nome (ex.: aluguel)'),
        ),
        const SizedBox(height: 12),
        MoneyField(controller: _value, label: 'Valor mensal'),
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: _submit,
          child: Text(_isEditing ? 'Salvar alterações' : 'Adicionar'),
        ),
      ]),
    );
  }
}
