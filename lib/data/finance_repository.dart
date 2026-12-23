import 'package:myhub/data/finance_snapshot.dart';

/// Contrato de persistência. Trocar a implementação (Drift, Hive, API...)
/// não exige mexer em nenhuma outra camada.
abstract interface class FinanceRepository {
  Future<FinanceSnapshot> load();
  Future<void> save(FinanceSnapshot snapshot);
}

/// Implementação provisória: mantém os dados só enquanto o app está aberto.
class InMemoryFinanceRepository implements FinanceRepository {
  FinanceSnapshot _snapshot = const FinanceSnapshot();

  @override
  Future<FinanceSnapshot> load() async => _snapshot;

  @override
  Future<void> save(FinanceSnapshot snapshot) async => _snapshot = snapshot;
}
