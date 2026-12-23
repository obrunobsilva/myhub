/// Cartão de crédito. Só guarda o necessário para o cálculo de faturas.
class CreditCard {
  const CreditCard({
    required this.id,
    required this.name,
    required this.closingDay,
    required this.dueDay,
  });

  final int id;
  final String name;
  final int closingDay;
  final int dueDay;
}
