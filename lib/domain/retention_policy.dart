/// Por quanto tempo o app guarda os gastos de meses passados.
enum RetentionPolicy {
  currentMonth('1 mês', 'Ao virar o mês, o anterior é apagado', 0),
  threeMonths('3 meses', 'Guarda o mês atual e os 3 anteriores', 3),
  oneYear('1 ano', 'Guarda o mês atual e os 12 anteriores', 12),
  forever('Para sempre', 'Nunca apaga automaticamente', null);

  const RetentionPolicy(this.label, this.description, this.months);

  final String label;
  final String description;

  /// Quantos meses passados ficam guardados; `null` = sem limite.
  final int? months;
}
