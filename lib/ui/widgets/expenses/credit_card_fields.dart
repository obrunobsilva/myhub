import 'package:material_ui/material_ui.dart';

import 'package:myhub/domain/credit_card.dart';
import 'package:myhub/ui/widgets/common/labeled_switch.dart';
import 'package:myhub/ui/widgets/common/number_wheel_field.dart';

/// Campos de compra parcelada: cartão (só no crédito), parcelas (roda de
/// 1 a 99) e, para compras antigas, quantas parcelas já foram pagas.
class CreditCardFields extends StatelessWidget {
  const CreditCardFields({
    super.key,
    required this.cards,
    required this.onCardChanged,
    required this.installments,
    required this.onInstallmentsChanged,
    required this.isOldPurchase,
    required this.onOldPurchaseChanged,
    required this.paidInstallments,
    this.preview,
    this.showCard = true,
    this.initialCardId,
  });

  final List<CreditCard> cards;
  final ValueChanged<int?> onCardChanged;
  final TextEditingController installments;
  final ValueChanged<String> onInstallmentsChanged;
  final bool isOldPurchase;
  final ValueChanged<bool> onOldPurchaseChanged;
  final TextEditingController paidInstallments;
  final String? preview;

  /// `false` nos outros parcelamentos (crediário): sem campo de cartão.
  final bool showCard;
  final int? initialCardId;

  @override
  Widget build(BuildContext context) {
    if (showCard && cards.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 12),
        child: Text(
          'Cadastre um cartão na aba Cartões antes de lançar compras no crédito.',
        ),
      );
    }

    // Parcelas pagas vão de 0 até (total de parcelas - 1).
    final total = int.tryParse(installments.text) ?? 1;
    final maxPaid = total > 1 ? total - 1 : 0;

    return Column(
      children: [
        if (showCard) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: initialCardId,
            decoration: const InputDecoration(labelText: 'Cartão'),
            items: [
              for (final c in cards)
                DropdownMenuItem(value: c.id, child: Text(c.name)),
            ],
            validator: (v) => v == null ? 'Escolha um cartão' : null,
            onChanged: onCardChanged,
          ),
        ],
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 88,
              child: NumberWheelField(
                controller: installments,
                label: 'Parcelas',
                sheetTitle: 'Número de parcelas',
                onChanged: (_) => onInstallmentsChanged(installments.text),
              ),
            ),
            if (isOldPurchase) ...[
              const SizedBox(width: 8),
              SizedBox(
                width: 88,
                child: NumberWheelField(
                  controller: paidInstallments,
                  label: 'Pagas',
                  sheetTitle: 'Parcelas já pagas',
                  min: 0,
                  max: maxPaid,
                ),
              ),
            ],
            const SizedBox(width: 8),
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: LabeledSwitch(
                      label: 'Compra antiga',
                      value: isOldPurchase,
                      onChanged: onOldPurchaseChanged,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (preview != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                preview!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
      ],
    );
  }
}
