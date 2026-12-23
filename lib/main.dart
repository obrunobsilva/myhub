import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:myhub/app.dart';
import 'package:myhub/data/file_finance_repository.dart';
import 'package:myhub/state/finance_controller.dart';
import 'package:myhub/state/finance_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');

  final controller = FinanceController(FileFinanceRepository());
  await controller.init();

  runApp(FinanceScope(notifier: controller, child: const MyHubApp()));
}
