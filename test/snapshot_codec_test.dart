import 'package:flutter_test/flutter_test.dart';
import 'package:myhub/data/finance_snapshot.dart';
import 'package:myhub/data/snapshot_codec.dart';
import 'package:myhub/domain/credit_card.dart';
import 'package:myhub/domain/expense.dart';
import 'package:myhub/domain/fixed_expense.dart';
import 'package:myhub/domain/payment_method.dart';
import 'package:myhub/domain/theme_preference.dart';
import 'package:myhub/domain/income_source.dart';

void main() {
  const codec = SnapshotCodec();

  final snapshot = FinanceSnapshot(
    onboarded: true,
    salary: 5000,
    incomeSources: const [IncomeSource(name: 'Freelance', value: 300.5)],
    themePreference: ThemePreference.dark,
    fixedExpenses: const [FixedExpense(name: 'Aluguel', value: 1500)],
    cards: const [
      CreditCard(id: 1, name: 'Nubank', closingDay: 10, dueDay: 17),
    ],
    expenses: [
      Expense(
        id: 1,
        description: 'Gasolina',
        total: 200,
        method: PaymentMethod.pix,
        date: DateTime(2026, 12, 1, 8),
      ),
      Expense(
        id: 2,
        description: 'Notebook',
        total: 2000,
        method: PaymentMethod.creditCard,
        date: DateTime(2026, 12, 11),
        cardId: 1,
        installments: 12,
      ),
    ],
  );

  test('encode -> decode preserva todos os dados', () {
    final decoded = codec.decode(codec.encode(snapshot));
    expect(decoded.salary, 5000);
    expect(decoded.incomeSources.single.name, 'Freelance');
    expect(decoded.incomeSources.single.value, 300.5);
    expect(decoded.themePreference, ThemePreference.dark);
    expect(decoded.fixedExpenses.single.name, 'Aluguel');
    expect(decoded.cards.single.closingDay, 10);
    expect(decoded.expenses.length, 2);
    expect(decoded.expenses.last.installments, 12);
    expect(decoded.expenses.last.cardId, 1);
    expect(decoded.expenses.first.date, DateTime(2026, 12, 1, 8));
  });

  test('rejeita JSON que não é do MyHub', () {
    expect(() => codec.decode('{"foo": 1}'), throwsFormatException);
  });

  test('rejeita texto que não é JSON', () {
    expect(() => codec.decode('isso não é json'), throwsFormatException);
  });

  test('rejeita versão futura', () {
    expect(
      () => codec.decode('{"app":"myhub","version":99,"data":{}}'),
      throwsFormatException,
    );
  });

  test('rejeita gasto no crédito apontando para cartão inexistente', () {
    final json = codec
        .encode(snapshot)
        .replaceFirst('"cardId": 1', '"cardId": 42');
    expect(() => codec.decode(json), throwsFormatException);
  });
}
