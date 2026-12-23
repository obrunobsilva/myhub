class MonthSummary {
  const MonthSummary({
    required this.income,
    required this.fixed,
    required this.variable,
    required this.cardInvoices,
  });

  final double income;
  final double fixed;
  final double variable;
  final double cardInvoices;

  double get spent => fixed + variable + cardInvoices;
  double get balance => income - spent;
}
