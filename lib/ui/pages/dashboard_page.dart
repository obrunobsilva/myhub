import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/date_utils.dart';
import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/pages/expenses_page.dart';
import 'package:myhub/ui/widgets/home/balance_card.dart';
import 'package:myhub/ui/widgets/home/expense_pie_card.dart';
import 'package:myhub/ui/widgets/home/total_expenses_card.dart';
import 'package:myhub/ui/widgets/common/content_width.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final summary = FinanceScope.of(context).summaryFor(now);
    return ContentWidth(
      child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Text(monthLabel(now), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        BalanceCard(summary: summary),
        const SizedBox(height: 12),
        ExpensePieCard(summary: summary),
        const SizedBox(height: 12),
        TotalExpensesCard(
          total: summary.spent,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const ExpensesPage()),
          ),
        ),
      ],
    ));
  }
}
