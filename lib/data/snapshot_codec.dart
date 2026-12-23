import 'dart:convert';

import 'package:myhub/domain/income_source.dart';
import 'package:myhub/domain/credit_card.dart';
import 'package:myhub/domain/expense.dart';
import 'package:myhub/domain/fixed_expense.dart';
import 'package:myhub/domain/payment_method.dart';
import 'package:myhub/domain/retention_policy.dart';
import 'package:myhub/domain/theme_preference.dart';
import 'package:myhub/data/finance_snapshot.dart';

/// Converte [FinanceSnapshot] de/para JSON. É o formato tanto do arquivo
/// salvo no aparelho quanto do backup exportado. `decode` valida tudo e
/// lança [FormatException] com mensagem legível se algo estiver errado.
class SnapshotCodec {
  const SnapshotCodec();

  static const _appId = 'myhub';
  static const currentVersion = 1;

  String encode(FinanceSnapshot s) =>
      const JsonEncoder.withIndent('  ').convert({
        'app': _appId,
        'version': currentVersion,
        'data': {
          'onboarded': s.onboarded,
          'salary': s.salary,
          'incomeSources': [
            for (final i in s.incomeSources) {'name': i.name, 'value': i.value},
          ],
          'themePreference': s.themePreference.name,
          'retention': s.retention.name,
          'fixedExpenses': [
            for (final f in s.fixedExpenses) {'name': f.name, 'value': f.value},
          ],
          'cards': [
            for (final c in s.cards)
              {
                'id': c.id,
                'name': c.name,
                'closingDay': c.closingDay,
                'dueDay': c.dueDay,
              },
          ],
          'expenses': [
            for (final e in s.expenses)
              {
                'id': e.id,
                'description': e.description,
                'total': e.total,
                'method': e.method.name,
                'date': e.date.toIso8601String(),
                'cardId': e.cardId,
                'installments': e.installments,
              },
          ],
        },
      });

  FinanceSnapshot decode(String source) {
    try {
      final root = jsonDecode(source);
      if (root is! Map || root['app'] != _appId) {
        throw const FormatException('Este arquivo não é um backup do MyHub.');
      }
      final version = root['version'];
      if (version is! int || version > currentVersion) {
        throw const FormatException(
          'Versão de backup não suportada. Atualize o app.',
        );
      }
      return _decodeData(Map<String, dynamic>.from(root['data'] as Map));
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Backup corrompido ou inválido.');
    }
  }

  FinanceSnapshot _decodeData(Map<String, dynamic> d) {
    final salary = (d['salary'] as num).toDouble();
    _check(salary >= 0, 'Renda inválida no backup.');

    // Backups antigos tinham uma única "renda extra"; viram uma fonte de renda.
    final sources = <IncomeSource>[];
    final rawSources = d['incomeSources'];
    if (rawSources is List) {
      for (final raw in rawSources) {
        sources.add(
          IncomeSource(
            name: (raw as Map)['name'] as String,
            value: (raw['value'] as num).toDouble(),
          ),
        );
      }
    } else if (d['extraIncome'] is num && (d['extraIncome'] as num) > 0) {
      sources.add(
        IncomeSource(
          name: 'Renda extra',
          value: (d['extraIncome'] as num).toDouble(),
        ),
      );
    }
    _check(
      sources.every((s) => s.value.isFinite && s.value >= 0),
      'Renda inválida no backup.',
    );

    final fixed = [
      for (final raw in d['fixedExpenses'] as List)
        FixedExpense(
          name: (raw as Map)['name'] as String,
          value: (raw['value'] as num).toDouble(),
        ),
    ];

    final cards = [
      for (final raw in d['cards'] as List)
        CreditCard(
          id: (raw as Map)['id'] as int,
          name: raw['name'] as String,
          closingDay: raw['closingDay'] as int,
          dueDay: raw['dueDay'] as int,
        ),
    ];
    _check(
      cards.every((c) => _isDay(c.closingDay) && _isDay(c.dueDay)),
      'Cartão com dia inválido no backup.',
    );
    _check(
      cards.map((c) => c.id).toSet().length == cards.length,
      'Cartões duplicados no backup.',
    );
    final cardIds = cards.map((c) => c.id).toSet();

    final expenses = <Expense>[];
    for (final raw in d['expenses'] as List) {
      final m = raw as Map;
      final method = PaymentMethod.values.byName(m['method'] as String);
      final cardId = m['cardId'] as int?;
      final installments = m['installments'] as int;
      final total = (m['total'] as num).toDouble();
      final isCredit = method == PaymentMethod.creditCard;

      _check(total.isFinite && total >= 0, 'Valor inválido no backup.');
      _check(
        installments >= 1 && installments <= 120,
        'Parcelas inválidas no backup.',
      );
      final isInstallment =
          isCredit || method == PaymentMethod.otherInstallments;
      _check(
        isCredit
            ? cardIds.contains(cardId)
            : cardId == null && (isInstallment || installments == 1),
        'Gasto inconsistente no backup.',
      );

      expenses.add(
        Expense(
          id: m['id'] as int,
          description: m['description'] as String,
          total: total,
          method: method,
          date: DateTime.parse(m['date'] as String),
          cardId: cardId,
          installments: installments,
        ),
      );
    }
    _check(
      expenses.map((e) => e.id).toSet().length == expenses.length,
      'Gastos duplicados no backup.',
    );

    final themeName = d['themePreference'] as String?;
    final retentionName = d['retention'] as String?;
    return FinanceSnapshot(
      onboarded: d['onboarded'] as bool,
      salary: salary,
      incomeSources: sources,
      fixedExpenses: fixed,
      cards: cards,
      expenses: expenses,
      themePreference: themeName == null
          ? ThemePreference.system
          : ThemePreference.values.byName(themeName),
      retention: retentionName == null
          ? RetentionPolicy.threeMonths
          : RetentionPolicy.values.byName(retentionName),
    );
  }

  bool _isDay(int day) => day >= 1 && day <= 31;

  void _check(bool condition, String message) {
    if (!condition) throw FormatException(message);
  }
}
