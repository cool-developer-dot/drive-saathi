import 'package:drive_saathi/data/crash/crash_reports.dart';
import 'package:drive_saathi/domain/clean_error.dart';

/// Remembers what would leave the phone.
class FakeCrashPlatform implements CrashPlatform {
  /// 'on', 'off' and the reports, in order.
  final events = <String>[];
  final sent = <CleanError>[];

  /// As when Google cannot be reached, or the build knows no project.
  bool broken = false;

  @override
  Future<void> turnOn() async => _do('on');

  @override
  Future<void> turnOff() async => _do('off');

  @override
  Future<void> send(CleanError error) async {
    _do('send');
    sent.add(error);
  }

  void _do(String event) {
    if (broken) throw StateError('cannot be reached');
    events.add(event);
  }
}
