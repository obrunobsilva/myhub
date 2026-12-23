import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:myhub/core/validators.dart';
import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/widgets/common/app_bottom_sheet.dart';

class AddCardSheet extends StatefulWidget {
  const AddCardSheet({super.key});

  static Future<void> show(BuildContext context) =>
      showAppBottomSheet(context, const AddCardSheet());

  @override
  State<AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<AddCardSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _closing = TextEditingController();
  final _due = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _closing.dispose();
    _due.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FinanceScope.of(context).addCard(
      name: _name.text,
      closingDay: int.parse(_closing.text),
      dueDay: int.parse(_due.text),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final dayFormatters = [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)];
    return Form(
      key: _formKey,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(
          controller: _name,
          decoration: const InputDecoration(labelText: 'Nome do cartão (opcional)'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _closing,
          keyboardType: TextInputType.number,
          inputFormatters: dayFormatters,
          validator: requiredDay,
          decoration: const InputDecoration(labelText: 'Dia de fechamento da fatura *'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _due,
          keyboardType: TextInputType.number,
          inputFormatters: dayFormatters,
          validator: requiredDay,
          decoration: const InputDecoration(labelText: 'Dia de vencimento da fatura *'),
        ),
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: _submit,
          child: const Text('Salvar cartão'),
        ),
      ]),
    );
  }
}
