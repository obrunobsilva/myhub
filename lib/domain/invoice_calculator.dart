import 'dart:collection';

import 'package:myhub/domain/credit_card.dart';
import 'package:myhub/domain/expense.dart';
import 'package:myhub/domain/invoice_item.dart';

/// Regras de fatura de cartão. Classe pura (sem Flutter) para ser testável.
class InvoiceCalculator {
  const InvoiceCalculator();

  /// Mês da fatura em que cai a parcela [installmentIndex] (0 = primeira).
  /// Compra feita depois do dia de fechamento entra na fatura do mês seguinte.
  DateTime invoiceMonth({
    required DateTime purchaseDate,
    required int closingDay,
    int installmentIndex = 0,
  }) {
    final shift = purchaseDate.day > closingDay ? 1 : 0;
    return DateTime(
      purchaseDate.year,
      purchaseDate.month + shift + installmentIndex,
    );
  }

  /// Data de vencimento da fatura do mês [invoiceMonth]. Se o vencimento é
  /// antes do fechamento no calendário, a fatura vence no mês seguinte.
  DateTime dueDate({
    required DateTime invoiceMonth,
    required int closingDay,
    required int dueDay,
  }) {
    final month = DateTime(
      invoiceMonth.year,
      invoiceMonth.month + (dueDay < closingDay ? 1 : 0),
    );
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    return DateTime(
      month.year,
      month.month,
      dueDay > lastDay ? lastDay : dueDay,
    );
  }

  /// Total da fatura de [card] por mês, em ordem cronológica.
  SplayTreeMap<DateTime, double> invoicesOf(
    CreditCard card,
    Iterable<Expense> expenses,
  ) {
    final invoices = SplayTreeMap<DateTime, double>();
    for (final e in expenses.where((e) => e.cardId == card.id)) {
      for (var i = 0; i < e.installments; i++) {
        final month = invoiceMonth(
          purchaseDate: e.date,
          closingDay: card.closingDay,
          installmentIndex: i,
        );
        invoices.update(
          month,
          (v) => v + e.installmentValue,
          ifAbsent: () => e.installmentValue,
        );
      }
    }
    return invoices;
  }

  /// Parcelas de [card] que caem na fatura de [month].
  List<InvoiceItem> itemsOf(
    CreditCard card,
    Iterable<Expense> expenses,
    DateTime month,
  ) {
    final target = DateTime(month.year, month.month);
    final items = <InvoiceItem>[];
    for (final e in expenses.where((e) => e.cardId == card.id)) {
      final first = invoiceMonth(
        purchaseDate: e.date,
        closingDay: card.closingDay,
      );
      final index =
          (target.year - first.year) * 12 + (target.month - first.month);
      if (index >= 0 && index < e.installments) {
        items.add(
          InvoiceItem(
            expense: e,
            installmentNumber: index + 1,
            amount: e.installmentValue,
          ),
        );
      }
    }
    return items;
  }

  /// Soma das faturas (todos os cartões) que caem em [month].
  double totalInMonth(
    Iterable<Expense> expenses,
    Iterable<CreditCard> cards,
    DateTime month,
  ) {
    var total = 0.0;
    for (final card in cards) {
      for (final item in itemsOf(card, expenses, month)) {
        total += item.amount;
      }
    }
    return total;
  }

  /// Último mês que ainda tem parcela a cair, ou `null` se não há compras no cartão.
  DateTime? lastInvoiceMonth(
    Iterable<Expense> expenses,
    Iterable<CreditCard> cards,
  ) {
    final cardsById = {for (final c in cards) c.id: c};
    DateTime? last;
    for (final e in expenses.where((e) => e.isCredit)) {
      final card = cardsById[e.cardId];
      if (card == null) continue;
      final month = invoiceMonth(
        purchaseDate: e.date,
        closingDay: card.closingDay,
        installmentIndex: e.installments - 1,
      );
      if (last == null || month.isAfter(last)) last = month;
    }
    return last;
  }
}
