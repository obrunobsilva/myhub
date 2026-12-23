import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/core/validators.dart';

/// Campo de texto com máscara de real (vírgula, R$).
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    required this.label,
    this.icon,
    this.required = true,
  });

  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, CurrencyInputFormatter()],
      validator: required ? requiredMoney : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon == null ? null : Icon(icon),
      ),
    );
  }
}
