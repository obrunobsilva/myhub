import 'package:intl/intl.dart';

/// Normaliza qualquer data para o primeiro dia do mês (chave de mês).
DateTime monthOf(DateTime date) => DateTime(date.year, date.month);

String monthLabel(DateTime date) {
  final text = DateFormat('MMMM y', 'pt_BR').format(date);
  return toBeginningOfSentenceCase(text) ?? text;
}
