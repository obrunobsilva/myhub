# MyHub

Aplicativo de finanças pessoais desenvolvido em **Flutter** para acompanhar, de forma simples e visual, quanto sobra do mês depois dos gastos.

O MyHub nasceu para resolver um problema real: organizar renda, gastos fixos, gastos do dia a dia e faturas de cartão em um só lugar, sem planilha e sem complicação.

## Funcionalidades

- **Resumo do mês** com a sobra, a renda total e um gráfico de rosca dividindo gastos fixos, gastos variáveis, faturas do cartão e sobra
- **Cadastro de gastos** com descrição, valor e forma de pagamento (Dinheiro, Pix ou Cartão)
- **Gastos fixos** que se repetem todo mês com o mesmo valor
- **Compras parceladas no cartão**, com controle de quantas parcelas já foram pagas
- **Cartões de crédito** com dia de fechamento e dia de vencimento da fatura
- **Histórico por mês**, navegando entre os meses para ver os gastos de cada período
- **Fontes de renda**: salário/renda fixa e rendas extras (freelance, aluguel, bônus)
- **Backup dos dados** com exportação e importação de arquivo
- **Retenção de histórico** configurável: 1 mês, 3 meses, 1 ano ou para sempre
- **Onboarding** de boas-vindas para configurar salário, rendas extras e gastos fixos no primeiro uso

## Tecnologias

- [Flutter](https://flutter.dev) / Dart
- Material 3

## Como rodar

Pré-requisito: [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado.

```bash
git clone https://github.com/obrunobsilva/myhub.git
cd myhub
flutter pub get
flutter run
```

## Build de release

```bash
flutter build apk --release
```

O APK gerado fica em `build/app/outputs/flutter-apk/app-release.apk` e pode ser instalado direto no aparelho.

## Autor

Desenvolvido por **Bruno Silva** — Flutter Developer | AI Engineer.

- Instagram: [@obrunobsilva](https://instagram.com/obrunobsilva)
- LinkedIn: [@obrunobsilva](https://www.linkedin.com/in/obrunobsilva)
