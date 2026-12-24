import '../data/remote/remote_store.dart';
import '../domain/remote_values.dart';

/// Made-up prices, so that the dev app can show the price chip without a
/// Firebase project. Never in the store app.
class SamplePrices implements RemoteSource {
  const SamplePrices();

  @override
  Future<Map<String, String>> fetch() async => const {
    RemoteValues.fuelPricesKey: '''
{
  "PK": {
    "currency": "PKR",
    "petrol": {"price": 272.89, "since": "2026-12-16"},
    "diesel": {"price": 279.65, "since": "2026-12-16"}
  },
  "AE": {
    "currency": "AED",
    "petrol": {"price": 2.62, "since": "2026-12-01"},
    "diesel": {"price": 2.85, "since": "2026-12-01"}
  }
}''',
  };
}
