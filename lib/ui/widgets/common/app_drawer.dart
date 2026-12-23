import 'package:material_ui/material_ui.dart';

import 'package:myhub/ui/pages/expenses_page.dart';
import 'package:myhub/ui/pages/settings_page.dart';

/// Menu lateral: janelas do app no topo e "Configurações" fixa no rodapé.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.selectedIndex, required this.onSelectTab});

  final int selectedIndex;
  final ValueChanged<int> onSelectTab;

  void _selectTab(BuildContext context, int index) {
    Navigator.pop(context);
    onSelectTab(index);
  }

  void _open(BuildContext context, Widget page) {
    final navigator = Navigator.of(context);
    navigator.pop(); // fecha o drawer
    navigator.push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Drawer(
      child: Column(children: [
        Container(
          width: double.infinity,
          color: scheme.primaryContainer,
          padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 24, 20, 24),
          child: Text(
            'MyHub',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold, color: scheme.onPrimaryContainer),
          ),
        ),
        Expanded(
          child: ListView(padding: EdgeInsets.zero, children: [
            ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Início'),
              selected: selectedIndex == 0,
              onTap: () => _selectTab(context, 0),
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text('Gastos'),
              onTap: () => _open(context, const ExpensesPage()),
            ),
            ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text('Cartões'),
              selected: selectedIndex == 1,
              onTap: () => _selectTab(context, 1),
            ),
          ]),
        ),
        const Divider(height: 1),
        SafeArea(
          top: false,
          child: ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Configurações'),
            onTap: () => _open(context, const SettingsPage()),
          ),
        ),
      ]),
    );
  }
}
