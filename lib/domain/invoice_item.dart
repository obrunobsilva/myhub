import 'package:myhub/domain/expense.dart';

/// Uma parcela de compra no cartão que cai na fatura de um mês específico.
class InvoiceItem {
  const InvoiceItem({
    required this.expense,
    required this.installmentNumber,
    required this.amount,
  });

  final Expense expense;

  /// Número da parcela nesta fatura (começa em 1).
  final int installmentNumber;

  /// Valor da parcela (não o total da compra).
  final double amount;

  int get totalInstallments => expense.installments;
}
