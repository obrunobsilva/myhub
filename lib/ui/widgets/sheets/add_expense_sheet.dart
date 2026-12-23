import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/core/date_utils.dart';
import 'package:myhub/core/validators.dart';
import 'package:myhub/domain/payment_method.dart';
import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/widgets/common/app_bottom_sheet.dart';
import 'package:myhub/ui/widgets/common/labeled_switch.dart';
import 'package:myhub/ui/widgets/common/money_field.dart';
import 'package:myhub/ui/widgets/expenses/credit_card_fields.dart';

class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({super.key});

  static Future<void> show(BuildContext context) =>
      showAppBottomSheet(context, const AddExpenseSheet());

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  final _amount = TextEditingController();
  final _installments = TextEditingController(text: '1');
  final _paid = TextEditingController(text: '0');

  var _isFixed = false; // gasto fixo: repete todo mês, sem forma de pagamento
  var _method = PaymentMethod.cash;
  var _amountIsTotal = false; // padrão do cartão: pedir valor da parcela
  var _isOldPurchase =
      false; // compra antiga: pede quantas parcelas já foram pagas
  int? _cardId;

  bool get _isCredit => !_isFixed && _method == PaymentMethod.creditCard;

  @override
  void initState() {
    super.initState();
    _amount.addListener(
      () => setState(() {}),
    ); // mantém o resumo das parcelas atualizado
  }

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    _installments.dispose();
    _paid.dispose();
    super.dispose();
  }

  String? get _preview {
    final n = int.tryParse(_installments.text);
    final amount = parseBrl(_amount.text);
    if (n == null || n < 1 || amount <= 0) return null;
    return _amountIsTotal
        ? '${n}x de ${brl.format(amount / n)}'
        : 'Total: ${brl.format(amount * n)}';
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final controller = FinanceScope.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (_isFixed) {
      controller.addFixedExpense(
        name: _description.text,
        value: parseBrl(_amount.text),
      );
    } else {
      final paid = _isOldPurchase ? (int.tryParse(_paid.text) ?? 0) : 0;
      final expense = controller.addExpense(
        description: _description.text,
        amount: parseBrl(_amount.text),
        method: _method,
        cardId: _cardId,
        installments: int.tryParse(_installments.text) ?? 1,
        amountIsTotal: _amountIsTotal,
        paidInstallments: paid,
      );
      final card = expense.isCredit
          ? controller.cardById(expense.cardId!)
          : null;
      if (card != null) {
        final month = monthLabel(controller.nextInvoiceMonthOf(card));
        messenger
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(
                paid > 0
                    ? 'Próxima parcela na fatura de $month'
                    : 'Entra na fatura de $month',
              ),
            ),
          );
      }
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cards = FinanceScope.of(context).cards;
    final canSave = !_isCredit || cards.isNotEmpty;

    final amountLabel = _isFixed
        ? 'Valor mensal'
        : _isCredit
        ? (_amountIsTotal ? 'Valor total' : 'Valor da parcela')
        : 'Valor';
    final amountField = MoneyField(controller: _amount, label: amountLabel);

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Gasto fixo'),
            subtitle: const Text('Se repete todo mês, com o mesmo valor'),
            value: _isFixed,
            onChanged: (v) => setState(() => _isFixed = v),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _description,
            validator: requiredText,
            decoration: InputDecoration(
              labelText: _isFixed
                  ? 'Nome (ex.: aluguel)'
                  : 'Que tipo de gasto? (ex.: gasolina)',
            ),
          ),
          const SizedBox(height: 12),
          if (_isCredit)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: amountField),
                const SizedBox(width: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Center(
                    child: LabeledSwitch(
                      label: 'Total',
                      value: _amountIsTotal,
                      onChanged: (v) => setState(() => _amountIsTotal = v),
                    ),
                  ),
                ),
              ],
            )
          else
            amountField,
          if (!_isFixed) ...[
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: SegmentedButton<PaymentMethod>(
                showSelectedIcon: false,
                segments: [
                  for (final m in PaymentMethod.values)
                    ButtonSegment(value: m, label: Text(m.label)),
                ],
                selected: {_method},
                onSelectionChanged: (s) => setState(() => _method = s.first),
              ),
            ),
          ],
          if (_isCredit)
            CreditCardFields(
              cards: cards,
              onCardChanged: (id) => _cardId = id,
              installments: _installments,
              onInstallmentsChanged: (_) {
                // Parcelas pagas nunca passam de (total - 1).
                final n = int.tryParse(_installments.text) ?? 1;
                final paid = int.tryParse(_paid.text) ?? 0;
                if (paid >= n) _paid.text = '${n > 1 ? n - 1 : 0}';
                setState(() {});
              },
              isOldPurchase: _isOldPurchase,
              onOldPurchaseChanged: (v) => setState(() => _isOldPurchase = v),
              paidInstallments: _paid,
              preview: _preview,
            ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: canSave ? _submit : null,
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}
