import 'package:material_ui/material_ui.dart';

import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/widgets/cards/credit_card_section.dart';
import 'package:myhub/ui/widgets/common/content_width.dart';
import 'package:myhub/ui/widgets/common/month_pager.dart';

class CardsPage extends StatelessWidget {
  const CardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = FinanceScope.of(context);
    if (controller.cards.isEmpty) {
      return const Center(
        child: Text(
          'Nenhum cartão cadastrado.\nAdicione um em Configurações.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return ContentWidth(
      child: MonthPager(
        builder: (context, month) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          itemCount: controller.cards.length,
          separatorBuilder: (_, _) => const SizedBox(height: 16),
          itemBuilder: (_, i) => CreditCardSection(
            card: controller.cards[i],
            controller: controller,
            month: month,
          ),
        ),
      ),
    );
  }
}
