import 'package:myhub/core/currency.dart';

String? requiredText(String? value) =>
    (value == null || value.trim().isEmpty) ? 'Campo obrigatório' : null;

String? requiredMoney(String? value) =>
    parseBrl(value ?? '') > 0 ? null : 'Informe um valor';

String? requiredDay(String? value) {
  final day = int.tryParse(value ?? '');
  return (day == null || day < 1 || day > 31) ? 'Dia entre 1 e 31' : null;
}

String? requiredInstallments(String? value) {
  final n = int.tryParse(value ?? '');
  return (n == null || n < 1 || n > 120) ? 'Entre 1 e 120' : null;
}
