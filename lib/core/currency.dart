import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Formato monetário brasileiro: R$ 1.234,56
final NumberFormat brl = NumberFormat.currency(locale: 'pt_BR', symbol: r'R$');

/// Converte o texto mascarado (ex.: "R$ 1.234,56") em double.
double parseBrl(String text) {
  final digits = text.replaceAll(RegExp(r'\D'), '');
  return digits.isEmpty ? 0 : int.parse(digits) / 100;
}

/// Máscara de dinheiro: o usuário digita só números e o campo formata.
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final text = brl.format(int.parse(digits) / 100);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
