import 'package:myhub/domain/payment_method.dart';

/// Gasto variável (dinheiro, Pix, cartão ou outro parcelamento, como
/// crediário). [total] é sempre o valor total da compra; nos parcelados,
/// a parcela é [total] / [installments].
class Expense {
  Expense({
    required this.id,
    required this.description,
    required this.total,
    required this.method,
    required this.date,
    this.cardId,
    this.installments = 1,
  })  : assert(installments >= 1),
        assert((method == PaymentMethod.creditCard) == (cardId != null),
            'Cartão é obrigatório se, e somente se, o método for crédito'),
        assert(
          method == PaymentMethod.creditCard ||
              method == PaymentMethod.otherInstallments ||
              installments == 1,
        );

  final int id;
  final String description;
  final double total;
  final PaymentMethod method;
  final DateTime date;
  final int? cardId;
  final int installments;

  bool get isCredit => method == PaymentMethod.creditCard;

  /// Parcelado fora do cartão (crediário etc.): parcela mensal sem fatura.
  bool get isOtherInstallments =>
      method == PaymentMethod.otherInstallments;

  bool get isInstallment => isCredit || isOtherInstallments;
  double get installmentValue => total / installments;
}
