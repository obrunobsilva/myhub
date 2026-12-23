import 'package:myhub/domain/credit_card.dart';
import 'package:myhub/domain/expense.dart';
import 'package:myhub/domain/fixed_expense.dart';
import 'package:myhub/domain/income_source.dart';
import 'package:myhub/domain/retention_policy.dart';
import 'package:myhub/domain/theme_preference.dart';

/// Retrato imutável de todos os dados do usuário.
class FinanceSnapshot {
  const FinanceSnapshot({
    this.onboarded = false,
    this.salary = 0,
    this.incomeSources = const [],
    this.fixedExpenses = const [],
    this.expenses = const [],
    this.cards = const [],
    this.themePreference = ThemePreference.system,
    this.retention = RetentionPolicy.threeMonths,
  });

  final bool onboarded;
  final double salary;
  final List<IncomeSource> incomeSources;
  final List<FixedExpense> fixedExpenses;
  final List<Expense> expenses;
  final List<CreditCard> cards;
  final ThemePreference themePreference;
  final RetentionPolicy retention;

  FinanceSnapshot copyWith({
    bool? onboarded,
    double? salary,
    List<IncomeSource>? incomeSources,
    List<FixedExpense>? fixedExpenses,
    List<Expense>? expenses,
    List<CreditCard>? cards,
    ThemePreference? themePreference,
    RetentionPolicy? retention,
  }) => FinanceSnapshot(
    onboarded: onboarded ?? this.onboarded,
    salary: salary ?? this.salary,
    incomeSources: incomeSources ?? this.incomeSources,
    fixedExpenses: fixedExpenses ?? this.fixedExpenses,
    expenses: expenses ?? this.expenses,
    cards: cards ?? this.cards,
    themePreference: themePreference ?? this.themePreference,
    retention: retention ?? this.retention,
  );
}
