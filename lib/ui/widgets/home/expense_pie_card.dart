import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import 'package:myhub/domain/month_summary.dart';
import 'package:myhub/ui/widgets/home/legend_row.dart';

class ExpensePieCard extends StatelessWidget {
  const ExpensePieCard({super.key, required this.summary});

  final MonthSummary summary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final slices = <({String label, double value, Color color})>[
      (label: 'Gastos fixos', value: summary.fixed, color: scheme.error),
      (label: 'Gastos variáveis', value: summary.variable, color: scheme.tertiary),
      (label: 'Faturas do cartão', value: summary.cardInvoices, color: scheme.secondary),
      (label: 'Sobra', value: summary.balance > 0 ? summary.balance : 0, color: scheme.primary),
    ];
    final visible = slices.where((s) => s.value > 0).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          SizedBox(
            height: 190,
            child: visible.isEmpty
                ? const Center(child: Text('Sem dados ainda'))
                : PieChart(PieChartData(
                    centerSpaceRadius: 50,
                    sectionsSpace: 3,
                    sections: [
                      for (final s in visible)
                        PieChartSectionData(value: s.value, color: s.color, title: '', radius: 36),
                    ],
                  )),
          ),
          const SizedBox(height: 12),
          for (final s in slices) LegendRow(color: s.color, label: s.label, value: s.value),
        ]),
      ),
    );
  }
}
