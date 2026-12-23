enum PaymentMethod {
  cash('Dinheiro'),
  pix('Pix'),
  creditCard('Cartão');

  const PaymentMethod(this.label);
  final String label;
}
