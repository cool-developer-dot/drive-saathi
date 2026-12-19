import 'country_profile.dart';

/// Raw signals the phone gives about where the user is. All are free to
/// read: no location permission is ever asked for just to pick a currency.
class RegionHints {
  const RegionHints({
    this.simCountry,
    this.networkCountry,
    this.timeZone,
    this.localeCountry,
    this.localeLanguage,
  });

  /// ISO country of the SIM card, e.g. "pk". Null without a SIM.
  final String? simCountry;

  /// ISO country of the mobile network the phone is on right now. Can be
  /// present without a SIM (emergency-only service) and differs from
  /// [simCountry] when roaming.
  final String? networkCountry;

  /// IANA time zone id, e.g. "Asia/Karachi".
  final String? timeZone;

  /// Country part of the phone's locale, e.g. "PK" in "ur_PK".
  final String? localeCountry;

  /// Language part of the phone's locale, e.g. "ur".
  final String? localeLanguage;
}

/// Where the guess came from, which also says how sure it is.
enum RegionSource {
  /// SIM card (and the network agrees, or there is no network). Sure.
  sim,

  /// Mobile network with no usable SIM. Sure.
  network,

  /// SIM from one country, network in another: roaming, or a foreign SIM.
  /// Suggests where the phone is now and offers the SIM's country.
  roaming,

  /// Time zone only. A good guess that the user should check.
  timeZone,

  /// Nothing reliable: the user must choose.
  unknown,
}

class DetectedRegion {
  const DetectedRegion({
    required this.source,
    this.profile,
    this.alternatives = const [],
  });

  /// The country to pre-select, or null when the user must choose.
  final CountryProfile? profile;
  final RegionSource source;

  /// Other likely countries, offered as one-tap choices.
  final List<CountryProfile> alternatives;

  /// True when the guess is solid enough to just confirm.
  bool get isConfident =>
      source == RegionSource.sim || source == RegionSource.network;
}

/// Guesses the user's country from SIM, network and time zone, in that order.
/// The user always confirms the result on the onboarding screen, and is made
/// to choose when nothing reliable is known (for example a phone with no SIM
/// and a factory time zone): a silent wrong default would put every amount
/// in the wrong currency.
abstract final class CountryDetector {
  /// Offered first when nothing is known: the markets the app is built for.
  static const homeMarkets = ['PK', 'AE', 'SA'];

  static DetectedRegion detect(RegionHints hints) {
    final sim = CountryProfile.byCode(hints.simCountry);
    final network = CountryProfile.byCode(hints.networkCountry);

    if (sim != null && network != null && sim.code != network.code) {
      // Where the phone is now is the better guess for where they drive,
      // but a visitor drives at home: offer the SIM's country too.
      return DetectedRegion(
        source: RegionSource.roaming,
        profile: network,
        alternatives: [sim],
      );
    }
    if (sim != null) {
      return DetectedRegion(source: RegionSource.sim, profile: sim);
    }
    if (network != null) {
      return DetectedRegion(source: RegionSource.network, profile: network);
    }

    final fromZone = CountryProfile.byCode(timeZoneCountries[hints.timeZone]);
    if (fromZone != null) {
      return DetectedRegion(source: RegionSource.timeZone, profile: fromZone);
    }

    return DetectedRegion(
      source: RegionSource.unknown,
      alternatives: suggestionsFor(hints),
    );
  }

  /// Quick choices when nothing is known: the phone's locale country when the
  /// phone is set to a local language (an "en_US" or "en_GB" phone says
  /// nothing about where it is), then the home markets. At most three.
  static List<CountryProfile> suggestionsFor(RegionHints hints) {
    final codes = <String>[
      if (hints.localeLanguage != null &&
          hints.localeLanguage!.toLowerCase() != 'en' &&
          CountryProfile.byCode(hints.localeCountry) != null)
        hints.localeCountry!.toUpperCase(),
      ...homeMarkets,
    ];
    return [
      for (final code in codes.toSet().take(3)) CountryProfile.byCode(code)!,
    ];
  }

  /// Time zones that map to exactly one supported country.
  static const Map<String, String> timeZoneCountries = {
    'Asia/Karachi': 'PK',
    'Asia/Dubai': 'AE',
    'Asia/Riyadh': 'SA',
    'Asia/Qatar': 'QA',
    'Asia/Kuwait': 'KW',
    'Asia/Muscat': 'OM',
    'Asia/Bahrain': 'BH',
    'Europe/London': 'GB',
    'Europe/Dublin': 'IE',
    'Europe/Berlin': 'DE',
    'Europe/Paris': 'FR',
    'Europe/Rome': 'IT',
    'Europe/Madrid': 'ES',
    'Europe/Amsterdam': 'NL',
    'America/New_York': 'US',
    'America/Chicago': 'US',
    'America/Denver': 'US',
    'America/Phoenix': 'US',
    'America/Los_Angeles': 'US',
    'America/Anchorage': 'US',
    'Pacific/Honolulu': 'US',
    'America/Toronto': 'CA',
    'America/Vancouver': 'CA',
    'America/Edmonton': 'CA',
    'America/Winnipeg': 'CA',
    'America/Halifax': 'CA',
    'America/St_Johns': 'CA',
    'America/Regina': 'CA',
    'Australia/Sydney': 'AU',
    'Australia/Melbourne': 'AU',
    'Australia/Brisbane': 'AU',
    'Australia/Perth': 'AU',
    'Australia/Adelaide': 'AU',
    'Australia/Hobart': 'AU',
    'Australia/Darwin': 'AU',
  };
}
