import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/core/date_utils.dart';
import 'package:myhub/core/validators.dart';
import 'package:myhub/domain/expense.dart';
import 'package:myhub/domain/payment_method.dart';
import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/widgets/common/app_bottom_sheet.dart';
import 'package:myhub/ui/widgets/common/labeled_switch.dart';
import 'package:myhub/ui/widgets/common/money_field.dart';
import 'package:myhub/ui/widgets/expenses/credit_card_fields.dart';

/// Tela de lançar gasto; com [initial], edita o gasto já registrado
/// (fixos têm tela própria, o FixedExpenseSheet).
class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({super.key, this.initial});

  final Expense? initial;

  static Future<void> show(BuildContext context, {Expense? initial}) =>
      showAppBottomSheet(context, AddExpenseSheet(initial: initial));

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

  bool get _isEditing => widget.initial != null;
  bool get _isCredit => !_isFixed && _method == PaymentMethod.creditCard;
  bool get _isInstallment =>
      !_isFixed &&
      (_method == PaymentMethod.creditCard ||
          _method == PaymentMethod.otherInstallments);

  /// Parcelas já pagas do gasto em edição (meses desde a compra).
  int get _initialPaid {
    final e = widget.initial;
    if (e == null || !e.isInstallment) return 0;
    final now = DateTime.now();
    final months =
        (now.year - e.date.year) * 12 + (now.month - e.date.month);
    return months.clamp(0, e.installments - 1);
  }

  @override
  void initState() {
    super.initState();
    final e = widget.initial;
    if (e != null) {
      _description.text = e.description;
      // Gasto em Pix abre com o botão Dinheiro/Pix selecionado e o
      // sub-seletor em Pix, preservando o método original.
      _method = e.method;
      _cardId = e.cardId;
      _installments.text = '${e.installments}';
      _amountIsTotal = true;
      _amount.text = brl.format(e.total);
      final paid = _initialPaid;
      _isOldPurchase = paid > 0;
      _paid.text = '$paid';
    }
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
    } else if (_isEditing) {
      final initial = widget.initial!;
      final paid = _isOldPurchase ? (int.tryParse(_paid.text) ?? 0) : 0;
      // Preserva a data original; só recua se as pagas mudaram ou se o
      // gasto virou parcelado agora.
      final keepDate =
          paid == _initialPaid && _isInstallment == initial.isInstallment;
      final now = DateTime.now();
      final date = keepDate
          ? initial.date
          : DateTime(now.year, now.month - paid, initial.date.day);
      controller.updateExpense(
        initial.id,
        description: _description.text,
        amount: parseBrl(_amount.text),
        method: _method,
        date: date,
        cardId: _cardId,
        installments: int.tryParse(_installments.text) ?? 1,
        amountIsTotal: _amountIsTotal,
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
        : _isInstallment
        ? (_amountIsTotal ? 'Valor total' : 'Valor da parcela')
        : 'Valor';
    final amountField = MoneyField(controller: _amount, label: amountLabel);

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_isEditing) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Gasto fixo'),
              subtitle: const Text('Se repete todo mês, com o mesmo valor'),
              value: _isFixed,
              onChanged: (v) => setState(() => _isFixed = v),
            ),
            const SizedBox(height: 8),
          ],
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
          if (_isInstallment)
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
            // Seletor principal e sub-seletor na mesma largura: a
            // largura intrínseca do principal manda, e o de baixo
            // estica até ela, dividido no meio.
            IntrinsicWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SegmentedButton<PaymentMethod>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: PaymentMethod.cash,
                          label: Text('Dinheiro/Pix'),
                        ),
                        ButtonSegment(
                          value: PaymentMethod.creditCard,
                          label: Text('Cartões'),
                        ),
                        ButtonSegment(
                          value: PaymentMethod.otherInstallments,
                          label: Text('Outros parcelamentos'),
                        ),
                      ],
                      // Pix conta como o botão Dinheiro/Pix selecionado; o
                      // método real (cash ou pix) é escolhido no sub-seletor.
                      selected: {
                        _method == PaymentMethod.pix
                            ? PaymentMethod.cash
                            : _method,
                      },
                      onSelectionChanged: (s) => setState(() {
                        // Voltando de Cartões/Outros, Dinheiro/Pix começa em
                        // Dinheiro; já estando em Pix, mantém Pix.
                        if (s.first != PaymentMethod.cash ||
                            _method != PaymentMethod.pix) {
                          _method = s.first;
                        }
                      }),
                    ),
                  ),
                  if (_method == PaymentMethod.cash ||
                      _method == PaymentMethod.pix) ...[
                    const SizedBox(height: 12),
                    // Dentro de Dinheiro/Pix, escolhe se foi dinheiro
                    // ou Pix, em botão do mesmo tamanho do de cima.
                    SegmentedButton<PaymentMethod>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: PaymentMethod.cash,
                          label: Text('Dinheiro'),
                        ),
                        ButtonSegment(
                          value: PaymentMethod.pix,
                          label: Text('Pix'),
                        ),
                      ],
                      selected: {_method},
                      onSelectionChanged: (s) =>
                          setState(() => _method = s.first),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (_isInstallment)
            CreditCardFields(
              cards: cards,
              showCard: _isCredit,
              initialCardId: _cardId,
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
            child: Text(_isEditing ? 'Salvar alterações' : 'Salvar'),
          ),
        ],
      ),
    );
  }
}
