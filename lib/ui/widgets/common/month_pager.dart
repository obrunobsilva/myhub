import 'package:material_ui/material_ui.dart';

import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/widgets/common/month_selector.dart';

/// Mostra o seletor de mês no topo e monta o conteúdo do mês escolhido.
/// Limites: até 3 meses para trás e, à frente, até o último mês com parcela.
class MonthPager extends StatefulWidget {
  const MonthPager({super.key, required this.builder});

  final Widget Function(BuildContext context, DateTime month) builder;

  @override
  State<MonthPager> createState() => _MonthPagerState();
}

class _MonthPagerState extends State<MonthPager> {
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final controller = FinanceScope.of(context);
    final range = controller.monthRange;

    var month = _selected ?? controller.currentMonth;
    if (month.isBefore(range.first)) month = range.first;
    if (month.isAfter(range.last)) month = range.last;
    final shown = month;

    return Column(
      children: [
        MonthSelector(
          month: shown,
          onPrevious: shown.isAfter(range.first)
              ? () => setState(
                  () => _selected = DateTime(shown.year, shown.month - 1),
                )
              : null,
          onNext: shown.isBefore(range.last)
              ? () => setState(
                  () => _selected = DateTime(shown.year, shown.month + 1),
                )
              : null,
        ),
        Expanded(child: widget.builder(context, shown)),
      ],
    );
  }
}
