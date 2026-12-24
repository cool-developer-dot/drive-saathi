import 'package:drive_saathi/data/statistics/usage_statistics.dart';

/// Remembers what would have gone to Firebase Analytics.
class FakeStatistics implements StatisticsPlatform {
  final calls = <String>[];
  bool fails = false;

  Future<void> _do(String call) async {
    if (fails) throw StateError('no Firebase');
    calls.add(call);
  }

  @override
  Future<void> turnOn() => _do('on');

  @override
  Future<void> turnOff() => _do('off');

  @override
  Future<void> count(UsageEvent event) => _do(event.id);
}
