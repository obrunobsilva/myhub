import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'package:myhub/data/finance_repository.dart';
import 'package:myhub/data/finance_snapshot.dart';
import 'package:myhub/data/snapshot_codec.dart';

/// Persiste os dados em um arquivo JSON na pasta de documentos do app.
class FileFinanceRepository implements FinanceRepository {
  FileFinanceRepository({this._codec = const SnapshotCodec()});

  static const _fileName = 'myhub_data.json';

  final SnapshotCodec _codec;
  Future<void> _pending = Future.value(); // serializa gravações

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  @override
  Future<FinanceSnapshot> load() async {
    final file = await _file();
    if (!await file.exists()) return const FinanceSnapshot();
    try {
      return _codec.decode(await file.readAsString());
    } on FormatException {
      // Não sobrescreve um arquivo ruim: guarda uma cópia e começa limpo.
      await file.rename('${file.path}.corrompido');
      return const FinanceSnapshot();
    }
  }

  @override
  Future<void> save(FinanceSnapshot snapshot) {
    final json = _codec.encode(snapshot);
    _pending = _pending.catchError((Object _) {}).then((_) async {
      final file = await _file();
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(json, flush: true);
      await tmp.rename(file.path); // gravação atômica
    });
    return _pending;
  }
}
