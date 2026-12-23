import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/currency.dart';
import 'package:myhub/data/backup_service.dart';
import 'package:myhub/state/finance_controller.dart';
import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/actions/backup_actions.dart';
import 'package:myhub/ui/widgets/common/content_width.dart';
import 'package:myhub/ui/widgets/common/section_header.dart';
import 'package:myhub/ui/widgets/settings/income_source_tile.dart';
import 'package:myhub/ui/widgets/settings/retention_section.dart';
import 'package:myhub/ui/widgets/sheets/add_card_sheet.dart';
import 'package:myhub/ui/widgets/sheets/income_source_sheet.dart';
import 'package:myhub/ui/widgets/sheets/salary_sheet.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, this.backupService = const BackupService()});

  final BackupService backupService;

  void _deleteSource(
    BuildContext context,
    FinanceController controller,
    int index,
  ) {
    final removed = controller.removeIncomeSource(index);
    if (removed == null) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('"${removed.source.name}" excluída'),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () =>
                controller.restoreIncomeSource(removed.source, removed.index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final controller = FinanceScope.of(context);
    final sources = controller.incomeSources;

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ContentWidth(
        child: ListView(
          children: [
            const SectionHeader('Ganhos'),
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: const Text('Editar renda fixa'),
              subtitle: Text(brl.format(controller.salary)),
              onTap: () => SalarySheet.show(context, controller.salary),
            ),
            ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('Adicionar outra fonte de renda'),
              subtitle: const Text('Freelance, aluguel, bônus...'),
              onTap: () => IncomeSourceSheet.show(context),
            ),
            ListTile(
              leading: const Icon(Icons.add_card),
              title: const Text('Adicionar cartão'),
              subtitle: const Text('Cadastre um novo cartão de crédito'),
              onTap: () => AddCardSheet.show(context),
            ),
            if (sources.isNotEmpty) ...[
              const SectionHeader('Outras fontes de renda'),
              for (var i = 0; i < sources.length; i++)
                IncomeSourceTile(
                  source: sources[i],
                  onEdit: () => IncomeSourceSheet.show(
                    context,
                    index: i,
                    initial: sources[i],
                  ),
                  onDelete: () => _deleteSource(context, controller, i),
                ),
            ],
            const Divider(height: 32),
            const SectionHeader('Backup'),
            ListTile(
              leading: const Icon(Icons.upload_file),
              title: const Text('Exportar dados'),
              subtitle: const Text('Gera um arquivo para guardar fora do app'),
              onTap: () => exportBackup(context, backupService),
            ),
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('Importar dados'),
              subtitle: const Text(
                'Restaura um backup e substitui os dados atuais',
              ),
              onTap: () => importBackup(context, backupService),
            ),
            const Divider(height: 32),
            const RetentionSection(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
