/// Gasto que se repete todo mês com o mesmo valor (aluguel, parcela do carro...).
class FixedExpense {
  const FixedExpense({required this.name, required this.value});

  final String name;
  final double value;
}
