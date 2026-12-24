/// Brands whose phones stop apps in the background to save battery, so that
/// reminder alerts can come late or not at all until the driver allows them.
abstract final class PhoneMaker {
  static const _strict = {
    'xiaomi',
    'redmi',
    'poco',
    'infinix',
    'tecno',
    'itel',
    'oppo',
    'realme',
    'oneplus',
    'vivo',
    'iqoo',
    'huawei',
    'honor',
  };

  /// [maker] is what Android calls the phone's manufacturer. Tecno, Infinix
  /// and itel report a longer company name.
  static bool stopsAppsToSaveBattery(String? maker) {
    final words = (maker ?? '').toLowerCase().split(RegExp('[^a-z]+'));
    return words.any(_strict.contains);
  }
}
