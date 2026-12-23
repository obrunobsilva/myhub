import 'package:flutter_test/flutter_test.dart';
import 'package:myhub/domain/credit_card.dart';
import 'package:myhub/domain/expense.dart';
import 'package:myhub/domain/invoice_calculator.dart';
import 'package:myhub/domain/payment_method.dart';

void main() {
  const calc = InvoiceCalculator();
  const card = CreditCard(id: 1, name: 'Nubank', closingDay: 10, dueDay: 17);

  Expense purchase(DateTime date, double total, {int n = 1}) => Expense(
        id: 1,
        description: 'Teste',
        total: total,
        method: PaymentMethod.creditCard,
        date: date,
        cardId: card.id,
        installments: n,
      );

  group('invoiceMonth', () {
    test('compra antes do fechamento cai no mês atual', () {
      expect(calc.invoiceMonth(purchaseDate: DateTime(2026, 12, 5), closingDay: 10), DateTime(2026, 12));
    });

    test('compra no dia do fechamento ainda cai no mês atual', () {
      expect(calc.invoiceMonth(purchaseDate: DateTime(2026, 12, 10), closingDay: 10), DateTime(2026, 12));
    });

    test('compra depois do fechamento vai para o mês seguinte', () {
      expect(calc.invoiceMonth(purchaseDate: DateTime(2026, 12, 11), closingDay: 10), DateTime(2027, 1));
    });

    test('parcelas viram o ano corretamente', () {
      expect(
        calc.invoiceMonth(purchaseDate: DateTime(2026, 12, 11), closingDay: 10, installmentIndex: 2),
        DateTime(2027, 3),
      );
    });
  });

  group('dueDate', () {
    test('vencimento depois do fechamento fica no mesmo mês', () {
      expect(calc.dueDate(invoiceMonth: DateTime(2026, 12), closingDay: 10, dueDay: 17), DateTime(2026, 12, 17));
    });

    test('vencimento antes do fechamento vai para o mês seguinte', () {
      expect(calc.dueDate(invoiceMonth: DateTime(2026, 12), closingDay: 25, dueDay: 5), DateTime(2027, 1, 5));
    });

    test('dia 31 em mês curto usa o último dia do mês', () {
      expect(calc.dueDate(invoiceMonth: DateTime(2027, 2), closingDay: 10, dueDay: 31), DateTime(2027, 2, 28));
    });
  });

  group('invoicesOf', () {
    test('divide compra parcelada mês a mês', () {
      final invoices = calc.invoicesOf(card, [purchase(DateTime(2026, 12, 11), 2000, n: 12)]);
      expect(invoices.length, 12);
      expect(invoices.keys.first, DateTime(2027, 1));
      expect(invoices.keys.last, DateTime(2027, 12));
      expect(invoices[DateTime(2027, 1)], closeTo(2000 / 12, 0.001));
    });

    test('soma compras na mesma fatura e ignora outros cartões', () {
      final other = Expense(
        id: 3,
        description: 'Outro cartão',
        total: 999,
        method: PaymentMethod.creditCard,
        date: DateTime(2026, 12, 5),
        cardId: 99,
      );
      final invoices = calc.invoicesOf(card, [
        purchase(DateTime(2026, 12, 2), 100),
        purchase(DateTime(2026, 12, 8), 50),
        other,
      ]);
      expect(invoices[DateTime(2026, 12)], 150);
    });
  });

  test('totalInMonth soma faturas de todos os cartões no mês', () {
    final total = calc.totalInMonth(
      [purchase(DateTime(2026, 12, 11), 300, n: 3)],
      [card],
      DateTime(2027, 2, 20),
    );
    expect(total, closeTo(100, 0.001));
  });
}
