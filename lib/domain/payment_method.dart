enum PaymentMethod {
  cash('Dinheiro'),
  pix('Pix'),
  creditCard('Cartão'),
  otherInstallments('Outros parcelamentos');

  const PaymentMethod(this.label);
  final String label;
}
