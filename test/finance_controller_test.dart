import 'package:flutter_test/flutter_test.dart';
import 'package:myhub/data/finance_repository.dart';
import 'package:myhub/domain/payment_method.dart';
import 'package:myhub/state/finance_controller.dart';

void main() {
  late FinanceController controller;

  setUp(() async {
    controller = FinanceController(
      InMemoryFinanceRepository(),
      now: () => DateTime(2026, 12, 14),
    );
    await controller.init();
  });

  void addPix(String name, double value) =>
      controller.addExpense(description: name, amount: value, method: PaymentMethod.pix);

  test('excluir e desfazer restaura o gasto na mesma posição', () {
    addPix('A', 10);
    addPix('B', 20);
    addPix('C', 30);

    final removed = controller.removeExpense(controller.expenses[1].id)!;
    expect(controller.expenses.map((e) => e.description), ['A', 'C']);

    controller.restoreExpense(removed.expense, removed.index);
    expect(controller.expenses.map((e) => e.description), ['A', 'B', 'C']);
  });

  test('desfazer funciona mesmo após lançar outro gasto (ids não são reaproveitados)', () {
    addPix('A', 10);
    final removed = controller.removeExpense(controller.expenses.single.id)!;
    addPix('B', 20);

    controller.restoreExpense(removed.expense, removed.index);
    expect(controller.expenses.length, 2);
  });

  test('importar backup substitui os dados e exportar gera o mesmo conteúdo', () async {
    addPix('Mercado', 150);
    final backup = controller.exportJson();

    final other = FinanceController(InMemoryFinanceRepository());
    await other.init();
    other.importJson(backup);

    expect(other.expenses.single.description, 'Mercado');
    expect(other.expenses.single.total, 150);
  });

  test('importar arquivo inválido não altera os dados', () {
    addPix('Mercado', 150);
    expect(() => controller.importJson('lixo'), throwsFormatException);
    expect(controller.expenses.length, 1);
  });

  test('compra no crédito com valor total divide em parcelas', () {
    controller.addCard(name: '', closingDay: 10, dueDay: 17);
    controller.addExpense(
      description: 'TV',
      amount: 2000,
      method: PaymentMethod.creditCard,
      cardId: controller.cards.single.id,
      installments: 12,
      amountIsTotal: true,
    );
    expect(controller.expenses.single.installmentValue, closeTo(2000 / 12, 0.001));
    expect(controller.cards.single.name, 'Cartão 1');
  });

  test('editar gasto comum mantém id e posição', () {
    addPix('Mercado', 150);
    addPix('Gasolina', 200);
    final id = controller.expenses.first.id;
    final edited = controller.updateExpense(
      id,
      description: 'Mercado grande',
      amount: 180,
      method: PaymentMethod.pix,
      date: controller.expenses.first.date,
    );
    expect(edited?.description, 'Mercado grande');
    expect(controller.expenses.map((e) => e.description),
        ['Mercado grande', 'Gasolina']);
    expect(controller.expenses.first.total, 180);
  });

  test('outros parcelamentos: parcela mensal sem cartão', () {
    controller.addExpense(
      description: 'Geladeira no crediário',
      amount: 300,
      method: PaymentMethod.otherInstallments,
      installments: 10,
      amountIsTotal: false,
      paidInstallments: 2,
    );
    final e = controller.expenses.single;
    expect(e.total, 3000);
    expect(e.cardId, isNull);
    // Compra recuada 2 meses: em dez/2026 cai a parcela 3/10.
    final items = controller.otherInstallmentsIn(DateTime(2026, 12, 1));
    expect(items.single.installmentNumber, 3);
    expect(items.single.amount, 300);
    expect(controller.summaryFor(DateTime(2026, 12, 1)).variable, 300);
    // Depois da última parcela (ago/2027) não aparece mais.
    expect(controller.otherInstallmentsIn(DateTime(2027, 9, 1)), isEmpty);
  });

  group('gastos fixos', () {
    test('adiciona, edita e remove', () {
      controller.addFixedExpense(name: ' Aluguel ', value: 1500);
      controller.addFixedExpense(name: 'Carro', value: 800);
      expect(controller.fixedExpenses.map((f) => f.name), ['Aluguel', 'Carro']);

      controller.updateFixedExpense(0, name: 'Aluguel novo', value: 1700);
      expect(controller.fixedExpenses.first.name, 'Aluguel novo');
      expect(controller.fixedExpenses.first.value, 1700);

      controller.removeFixedExpense(1);
      expect(controller.fixedExpenses.length, 1);
    });

    test('desfazer exclusão restaura na mesma posição', () {
      controller.addFixedExpense(name: 'A', value: 10);
      controller.addFixedExpense(name: 'B', value: 20);
      controller.addFixedExpense(name: 'C', value: 30);

      final removed = controller.removeFixedExpense(1)!;
      expect(controller.fixedExpenses.map((f) => f.name), ['A', 'C']);

      controller.restoreFixedExpense(removed.expense, removed.index);
      expect(controller.fixedExpenses.map((f) => f.name), ['A', 'B', 'C']);
    });

    test('o resumo do mês reflete a edição', () {
      controller.addFixedExpense(name: 'Aluguel', value: 1000);
      expect(controller.summaryFor(DateTime(2026, 12, 14)).fixed, 1000);
      controller.updateFixedExpense(0, name: 'Aluguel', value: 1200);
      expect(controller.summaryFor(DateTime(2026, 12, 14)).fixed, 1200);
    });
  });
}
