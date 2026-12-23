import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Parte dependente de plataforma do backup: compartilhar e escolher arquivo.
class BackupService {
  const BackupService();

  /// Abre a folha de compartilhamento do sistema com o arquivo de backup
  /// (salvar no Drive, enviar no WhatsApp, etc.).
  Future<void> shareJson(String json, String fileName) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(json, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: 'Backup do MyHub',
      ),
    );
  }

  /// Deixa o usuário escolher um arquivo .json e devolve o conteúdo
  /// (ou `null` se ele cancelar).
  Future<String?> pickJson() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty) return null; // cancelou
    final bytes = await files.first.readAsBytes();
    return utf8.decode(bytes);
  }
}
