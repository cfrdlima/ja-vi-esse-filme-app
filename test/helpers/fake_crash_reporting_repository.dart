import 'package:ja_vi_esse_filme/features/diagnostics/domain/entities/crash_report.dart';
import 'package:ja_vi_esse_filme/features/diagnostics/domain/repositories/crash_reporting_repository.dart';

/// Guarda em memória o consentimento e os relatórios recebidos. [failure],
/// quando definido, é lançado por `enable`, `disable` e `record`.
class FakeCrashReportingRepository implements CrashReportingRepository {
  FakeCrashReportingRepository({this.isEnabled = false});

  @override
  bool isEnabled;

  Object? failure;
  final List<CrashReport> recorded = [];

  @override
  Future<void> enable() async {
    _throwIfFailing();
    isEnabled = true;
  }

  @override
  // Como o repositório real, para de enviar mesmo quando falha ao gravar.
  Future<void> disable() async {
    isEnabled = false;
    _throwIfFailing();
  }

  @override
  Future<void> record(CrashReport report) async {
    _throwIfFailing();
    recorded.add(report);
  }

  void _throwIfFailing() {
    final failure = this.failure;
    if (failure != null) throw failure;
  }
}
