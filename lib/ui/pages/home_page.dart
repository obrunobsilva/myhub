import 'package:material_ui/material_ui.dart';

import 'package:myhub/ui/pages/cards_page.dart';
import 'package:myhub/ui/pages/dashboard_page.dart';
import 'package:myhub/ui/widgets/common/app_drawer.dart';
import 'package:myhub/ui/widgets/common/theme_menu_button.dart';
import 'package:myhub/ui/widgets/sheets/add_expense_sheet.dart';

/// Estrutura principal: drawer e botão de adicionar gasto (só na aba Início).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final onDashboard = _index == 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(onDashboard ? 'MyHub' : 'Cartões'),
        actions: const [ThemeMenuButton()],
      ),
      drawer: AppDrawer(
        selectedIndex: _index,
        onSelectTab: (i) => setState(() => _index = i),
      ),
      body: onDashboard ? const DashboardPage() : const CardsPage(),
      floatingActionButton: onDashboard
          ? FloatingActionButton(
              onPressed: () => AddExpenseSheet.show(context),
              tooltip: 'Adicionar gasto',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
