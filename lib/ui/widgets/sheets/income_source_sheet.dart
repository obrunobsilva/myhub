import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/core/validators.dart';
import 'package:myhub/domain/income_source.dart';
import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/widgets/common/app_bottom_sheet.dart';
import 'package:myhub/ui/widgets/common/money_field.dart';

/// Formulário para criar ou editar uma outra fonte de renda.
/// Sem [index] é uma fonte nova; com [index] edita a fonte [initial].
class IncomeSourceSheet extends StatefulWidget {
  const IncomeSourceSheet({super.key, this.index, this.initial});

  final int? index;
  final IncomeSource? initial;

  static Future<void> show(
    BuildContext context, {
    int? index,
    IncomeSource? initial,
  }) => showAppBottomSheet(
    context,
    IncomeSourceSheet(index: index, initial: initial),
  );

  @override
  State<IncomeSourceSheet> createState() => _IncomeSourceSheetState();
}

class _IncomeSourceSheetState extends State<IncomeSourceSheet> {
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
      controller.updateIncomeSource(
        widget.index!,
        name: _name.text,
        value: value,
      );
    } else {
      controller.addIncomeSource(name: _name.text, value: value);
    }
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
              _isEditing ? 'Editar fonte de renda' : 'Nova fonte de renda',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            validator: requiredText,
            decoration: const InputDecoration(
              labelText: 'Nome (ex.: freelance)',
            ),
          ),
          const SizedBox(height: 12),
          MoneyField(controller: _value, label: 'Valor mensal'),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: _submit,
            child: Text(_isEditing ? 'Salvar alterações' : 'Adicionar'),
          ),
        ],
      ),
    );
  }
}
