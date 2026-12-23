import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'package:myhub/data/backup_service.dart';
import 'package:myhub/state/finance_scope.dart';

Future<void> exportBackup(BuildContext context, BackupService service) async {
  final controller = FinanceScope.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
  try {
    await service.shareJson(controller.exportJson(), 'myhub_backup_$stamp.json');
  } catch (_) {
    messenger.showSnackBar(const SnackBar(content: Text('Não foi possível exportar os dados.')));
  }
}

Future<void> importBackup(BuildContext context, BackupService service) async {
  final controller = FinanceScope.of(context);
  final messenger = ScaffoldMessenger.of(context);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Importar dados'),
      content: const Text(
        'Isso substitui TODOS os dados atuais pelos do arquivo de backup. '
        'Quer continuar?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Escolher arquivo'),
        ),
      ],
    ),
  );
  if (confirmed != true) return;

  try {
    final source = await service.pickJson();
    if (source == null) return; // usuário cancelou
    controller.importJson(source);
    messenger.showSnackBar(const SnackBar(content: Text('Dados importados com sucesso.')));
  } on FormatException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  } catch (_) {
    messenger.showSnackBar(const SnackBar(content: Text('Não foi possível ler o arquivo.')));
  }
}
