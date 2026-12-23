import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:myhub/core/date_utils.dart';
import 'package:myhub/data/finance_repository.dart';
import 'package:myhub/data/finance_snapshot.dart';
import 'package:myhub/data/snapshot_codec.dart';
import 'package:myhub/domain/credit_card.dart';
import 'package:myhub/domain/expense.dart';
import 'package:myhub/domain/fixed_expense.dart';
import 'package:myhub/domain/income_source.dart';
import 'package:myhub/domain/invoice_calculator.dart';
import 'package:myhub/domain/invoice_item.dart';
import 'package:myhub/domain/month_summary.dart';
import 'package:myhub/domain/payment_method.dart';
import 'package:myhub/domain/retention_policy.dart';
import 'package:myhub/domain/theme_preference.dart';

/// Orquestra casos de uso. Não contém regra de fatura (isso é do
/// [InvoiceCalculator]) nem sabe como os dados são persistidos.
class FinanceController extends ChangeNotifier {
  FinanceController(
    this._repository, {
    this._calculator = const InvoiceCalculator(),
    this._codec = const SnapshotCodec(),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final FinanceRepository _repository;
  final InvoiceCalculator _calculator;
  final SnapshotCodec _codec;
  final DateTime Function() _now;

  FinanceSnapshot _data = const FinanceSnapshot();
  bool _loaded = false;

  // Contadores monotônicos: um id nunca é reaproveitado na sessão, o que
  // garante que "desfazer exclusão" sempre consegue restaurar o gasto.
  int _expenseSeq = 1;
  int _cardSeq = 1;

  bool get isLoaded => _loaded;
  bool get onboarded => _data.onboarded;
  double get salary => _data.salary;
  List<IncomeSource> get incomeSources =>
      List.unmodifiable(_data.incomeSources);
  double get totalIncome =>
      _data.salary + _data.incomeSources.fold(0.0, (sum, i) => sum + i.value);
  ThemePreference get themePreference => _data.themePreference;
  RetentionPolicy get retention => _data.retention;
  List<FixedExpense> get fixedExpenses =>
      List.unmodifiable(_data.fixedExpenses);
  List<Expense> get expenses => List.unmodifiable(_data.expenses);
  List<CreditCard> get cards => List.unmodifiable(_data.cards);

  Future<void> init() async {
    _data = await _repository.load();
    if (_removeExpired()) {
      unawaited(
        _repository
            .save(_data)
            .catchError((Object e) => debugPrint('Falha ao salvar dados: $e')),
      );
    }
    _syncCounters();
    _loaded = true;
    notifyListeners();
  }

  /// Conclui o cadastro inicial. Gastos fixos e fontes de renda já foram
  /// salvos pelas telas de cadastro; aqui só gravamos a renda fixa.
  void completeOnboarding({required double salary}) {
    _update(_data.copyWith(onboarded: true, salary: salary));
  }

  /// Edita a renda fixa (salário).
  void updateSalary(double value) => _update(_data.copyWith(salary: value));

  void addIncomeSource({required String name, required double value}) {
    final source = IncomeSource(name: name.trim(), value: value);
    _update(_data.copyWith(incomeSources: [..._data.incomeSources, source]));
  }

  void updateIncomeSource(
    int index, {
    required String name,
    required double value,
  }) {
    if (index < 0 || index >= _data.incomeSources.length) return;
    final list = [..._data.incomeSources];
    list[index] = IncomeSource(name: name.trim(), value: value);
    _update(_data.copyWith(incomeSources: list));
  }

  /// Remove uma fonte de renda e devolve o que saiu (e onde estava) para o "Desfazer".
  ({IncomeSource source, int index})? removeIncomeSource(int index) {
    if (index < 0 || index >= _data.incomeSources.length) return null;
    final list = [..._data.incomeSources];
    final removed = list.removeAt(index);
    _update(_data.copyWith(incomeSources: list));
    return (source: removed, index: index);
  }

  void restoreIncomeSource(IncomeSource source, int index) {
    final list = [..._data.incomeSources];
    list.insert(index.clamp(0, list.length), source);
    _update(_data.copyWith(incomeSources: list));
  }

  void setThemePreference(ThemePreference preference) =>
      _update(_data.copyWith(themePreference: preference));

  /// Muda por quanto tempo o histórico é guardado e já apaga o que ficou
  /// fora do novo prazo.
  void setRetention(RetentionPolicy policy) {
    _data = _data.copyWith(retention: policy);
    _removeExpired();
    _update(_data);
  }

  /// Quantos gastos seriam apagados agora se o prazo fosse [policy].
  int expiredCountFor(RetentionPolicy policy) {
    final cutoff = _cutoffFor(policy);
    if (cutoff == null) return 0;
    return _data.expenses.where((e) => _isExpired(e, cutoff)).length;
  }

  void addCard({
    required String name,
    required int closingDay,
    required int dueDay,
  }) {
    final id = _cardSeq++;
    final card = CreditCard(
      id: id,
      name: name.trim().isEmpty ? 'Cartão $id' : name.trim(),
      closingDay: closingDay,
      dueDay: dueDay,
    );
    _update(_data.copyWith(cards: [..._data.cards, card]));
  }

  /// [amountIsTotal] só vale para parcelados (cartão ou outros
  /// parcelamentos): `true` = [amount] é o valor total da compra;
  /// `false` = [amount] é o valor de cada parcela.
  ///
  /// [paidInstallments] registra compra antiga: a compra é recuada no tempo
  /// em tantos meses, e assim a próxima parcela cai no próximo mês/fatura.
  Expense addExpense({
    required String description,
    required double amount,
    required PaymentMethod method,
    int? cardId,
    int installments = 1,
    bool amountIsTotal = true,
    int paidInstallments = 0,
  }) {
    final isCredit = method == PaymentMethod.creditCard;
    final isInstallment =
        isCredit || method == PaymentMethod.otherInstallments;
    final count = isInstallment ? installments : 1;
    final paid = isInstallment ? paidInstallments.clamp(0, count - 1) : 0;
    final total = isInstallment && !amountIsTotal ? amount * count : amount;
    final expense = Expense(
      id: _expenseSeq++,
      description: description.trim(),
      total: total,
      method: method,
      date: _monthsAgo(_now(), paid),
      cardId: isCredit ? cardId : null,
      installments: count,
    );
    _update(_data.copyWith(expenses: [..._data.expenses, expense]));
    return expense;
  }

  /// Edita um gasto já registrado, mantendo o id. [date] é a data da compra
  /// (a tela decide se preserva a original ou recua pelas parcelas pagas).
  /// Devolve o gasto editado, ou `null` se o id não existir.
  Expense? updateExpense(
    int id, {
    required String description,
    required double amount,
    required PaymentMethod method,
    required DateTime date,
    int? cardId,
    int installments = 1,
    bool amountIsTotal = true,
  }) {
    final index = _data.expenses.indexWhere((e) => e.id == id);
    if (index < 0) return null;
    final isCredit = method == PaymentMethod.creditCard;
    final isInstallment =
        isCredit || method == PaymentMethod.otherInstallments;
    final count = isInstallment ? installments : 1;
    final total = isInstallment && !amountIsTotal ? amount * count : amount;
    final expense = Expense(
      id: id,
      description: description.trim(),
      total: total,
      method: method,
      date: date,
      cardId: isCredit ? cardId : null,
      installments: count,
    );
    final list = [..._data.expenses];
    list[index] = expense;
    _update(_data.copyWith(expenses: list));
    return expense;
  }

  void addFixedExpense({required String name, required double value}) {
    final fixed = FixedExpense(name: name.trim(), value: value);
    _update(_data.copyWith(fixedExpenses: [..._data.fixedExpenses, fixed]));
  }

  void updateFixedExpense(
    int index, {
    required String name,
    required double value,
  }) {
    if (index < 0 || index >= _data.fixedExpenses.length) return;
    final list = [..._data.fixedExpenses];
    list[index] = FixedExpense(name: name.trim(), value: value);
    _update(_data.copyWith(fixedExpenses: list));
  }

  /// Remove um gasto fixo e devolve o que saiu (e onde estava) para o "Desfazer".
  ({FixedExpense expense, int index})? removeFixedExpense(int index) {
    if (index < 0 || index >= _data.fixedExpenses.length) return null;
    final list = [..._data.fixedExpenses];
    final removed = list.removeAt(index);
    _update(_data.copyWith(fixedExpenses: list));
    return (expense: removed, index: index);
  }

  void restoreFixedExpense(FixedExpense expense, int index) {
    final list = [..._data.fixedExpenses];
    list.insert(index.clamp(0, list.length), expense);
    _update(_data.copyWith(fixedExpenses: list));
  }

  /// Remove um gasto e devolve o que foi removido (e onde estava) para que a
  /// UI possa oferecer "Desfazer" via [restoreExpense].
  ({Expense expense, int index})? removeExpense(int id) {
    final index = _data.expenses.indexWhere((e) => e.id == id);
    if (index < 0) return null;
    final expense = _data.expenses[index];
    _update(_data.copyWith(expenses: [..._data.expenses]..removeAt(index)));
    return (expense: expense, index: index);
  }

  void restoreExpense(Expense expense, int index) {
    if (_data.expenses.any((e) => e.id == expense.id)) return;
    final list = [..._data.expenses];
    list.insert(index.clamp(0, list.length), expense);
    _update(_data.copyWith(expenses: list));
  }

  /// JSON completo para backup.
  String exportJson() => _codec.encode(_data);

  /// Substitui TODOS os dados atuais pelo conteúdo do backup.
  /// Lança [FormatException] (sem alterar nada) se o arquivo for inválido.
  void importJson(String source) {
    _data = _codec.decode(source);
    _removeExpired();
    _update(_data);
    _syncCounters();
  }

  CreditCard? cardById(int id) {
    for (final c in _data.cards) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Mês atual (primeiro dia).
  DateTime get currentMonth => monthOf(_now());

  /// Meses navegáveis: para trás, até onde o prazo de histórico permite (ou até
  /// o mês mais antigo, se for "para sempre") e, à frente, até o último mês
  /// que tenha parcela de cartão (no mínimo o mês atual).
  ({DateTime first, DateTime last}) get monthRange {
    final current = currentMonth;
    final lastInvoice = _calculator.lastInvoiceMonth(
      _data.expenses,
      _data.cards,
    );
    var last = (lastInvoice != null && lastInvoice.isAfter(current))
        ? lastInvoice
        : current;
    for (final e in _data.expenses.where((e) => e.isOtherInstallments)) {
      final end = DateTime(e.date.year, e.date.month + e.installments - 1);
      if (end.isAfter(last)) last = end;
    }

    final months = _data.retention.months;
    DateTime first;
    if (months != null) {
      first = DateTime(current.year, current.month - months);
    } else {
      final earliest = _earliestMonth();
      first = (earliest != null && earliest.isBefore(current))
          ? earliest
          : current;
    }
    return (first: first, last: last);
  }

  /// Gastos em dinheiro/Pix lançados no mês.
  List<Expense> commonExpensesIn(DateTime month) {
    final key = monthOf(month);
    return _data.expenses
        .where((e) => !e.isInstallment && monthOf(e.date) == key)
        .toList();
  }

  /// Parcelas de outros parcelamentos (crediário etc.) que caem no mês:
  /// uma por mês a partir do mês da compra, pelo valor da parcela.
  List<InvoiceItem> otherInstallmentsIn(DateTime month) {
    final key = monthOf(month);
    final items = <InvoiceItem>[];
    for (final e in _data.expenses.where((e) => e.isOtherInstallments)) {
      final start = monthOf(e.date);
      final index =
          (key.year - start.year) * 12 + (key.month - start.month);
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

  /// Parcelas de [card] que caem na fatura do mês.
  List<InvoiceItem> invoiceItemsOf(CreditCard card, DateTime month) =>
      _calculator.itemsOf(card, _data.expenses, month);

  /// Parcelas de todos os cartões que caem no mês.
  List<InvoiceItem> cardItemsIn(DateTime month) => [
    for (final card in _data.cards) ...invoiceItemsOf(card, month),
  ];

  /// Fatura em que uma compra feita hoje no [card] entra (considera o fechamento).
  DateTime nextInvoiceMonthOf(CreditCard card) => _calculator.invoiceMonth(
    purchaseDate: _now(),
    closingDay: card.closingDay,
  );

  /// Resumo do mês. Total = fixos + dinheiro/Pix do mês + parcelas de cartão
  /// que caem nas faturas do mês (valor da parcela, não da compra inteira).
  MonthSummary summaryFor(DateTime month) => MonthSummary(
    income: totalIncome,
    fixed: _data.fixedExpenses.fold(0.0, (sum, f) => sum + f.value),
    variable:
        commonExpensesIn(month).fold(0.0, (sum, e) => sum + e.total) +
        otherInstallmentsIn(month).fold(0.0, (sum, i) => sum + i.amount),
    cardInvoices: cardItemsIn(month).fold(0.0, (sum, i) => sum + i.amount),
  );

  DateTime dueDateOf(CreditCard card, DateTime invoiceMonth) =>
      _calculator.dueDate(
        invoiceMonth: invoiceMonth,
        closingDay: card.closingDay,
        dueDay: card.dueDay,
      );

  /// Primeiro mês de corte: gastos que terminam antes dele já expiraram.
  /// `null` = sem prazo (nada expira).
  DateTime? _cutoffFor(RetentionPolicy policy) {
    final months = policy.months;
    if (months == null) return null;
    final current = currentMonth;
    return DateTime(current.year, current.month - months);
  }

  /// Um gasto expira quando o último mês em que ele aparece já ficou antes do
  /// corte. Compra parcelada com parcela ainda por vir nunca expira.
  bool _isExpired(Expense e, DateTime cutoff) {
    var lastMonth = monthOf(e.date);
    if (e.isOtherInstallments) {
      lastMonth = DateTime(e.date.year, e.date.month + e.installments - 1);
    }
    if (e.isCredit) {
      final card = cardById(e.cardId!);
      if (card != null) {
        lastMonth = _calculator.invoiceMonth(
          purchaseDate: e.date,
          closingDay: card.closingDay,
          installmentIndex: e.installments - 1,
        );
      }
    }
    return lastMonth.isBefore(cutoff);
  }

  /// Apaga os gastos fora do prazo. Devolve `true` se apagou algum.
  bool _removeExpired() {
    final cutoff = _cutoffFor(_data.retention);
    if (cutoff == null) return false;
    final kept = _data.expenses.where((e) => !_isExpired(e, cutoff)).toList();
    if (kept.length == _data.expenses.length) return false;
    _data = _data.copyWith(expenses: kept);
    return true;
  }

  DateTime? _earliestMonth() {
    DateTime? earliest;
    for (final e in _data.expenses) {
      var month = monthOf(e.date);
      if (e.isCredit) {
        final card = cardById(e.cardId!);
        if (card != null) {
          month = _calculator.invoiceMonth(
            purchaseDate: e.date,
            closingDay: card.closingDay,
          );
        }
      }
      if (earliest == null || month.isBefore(earliest)) earliest = month;
    }
    return earliest;
  }

  DateTime _monthsAgo(DateTime date, int months) {
    if (months == 0) return date;
    final target = DateTime(date.year, date.month - months);
    final lastDay = DateTime(target.year, target.month + 1, 0).day;
    return DateTime(
      target.year,
      target.month,
      date.day > lastDay ? lastDay : date.day,
    );
  }

  void _update(FinanceSnapshot next) {
    _data = next;
    notifyListeners();
    unawaited(
      _repository
          .save(next)
          .catchError((Object e) => debugPrint('Falha ao salvar dados: $e')),
    );
  }

  void _syncCounters() {
    final maxExpense = _data.expenses.fold(0, (m, e) => e.id > m ? e.id : m);
    final maxCard = _data.cards.fold(0, (m, c) => c.id > m ? c.id : m);
    _expenseSeq = maxExpense + 1 > _expenseSeq ? maxExpense + 1 : _expenseSeq;
    _cardSeq = maxCard + 1 > _cardSeq ? maxCard + 1 : _cardSeq;
  }
}
