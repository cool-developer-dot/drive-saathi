import 'dart:ui';

import 'package:drive_saathi/core/l10n/labels.dart';
import 'package:drive_saathi/domain/country/country_detector.dart';
import 'package:drive_saathi/domain/country/country_profile.dart';
import 'package:drive_saathi/domain/units.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CountryDetector', () {
    // The six launch markets from the Week 1 exit check: the SIM decides,
    // whatever the time zone says, and sets currency and units.
    for (final (sim, currency, distance) in [
      ('pk', 'PKR', DistanceUnit.km),
      ('ae', 'AED', DistanceUnit.km),
      ('sa', 'SAR', DistanceUnit.km),
      ('gb', 'GBP', DistanceUnit.mi),
      ('de', 'EUR', DistanceUnit.km),
      ('us', 'USD', DistanceUnit.mi),
    ]) {
      test('a $sim SIM gives $currency and ${distance.name}', () {
        final result = CountryDetector.detect(
          RegionHints(simCountry: sim, networkCountry: sim, timeZone: 'UTC'),
        );
        expect(result.source, RegionSource.sim);
        expect(result.isConfident, isTrue);
        expect(result.profile!.code, sim.toUpperCase());
        expect(result.profile!.currencyCode, currency);
        expect(result.profile!.distanceUnit, distance);
      });
    }

    test('no SIM: the mobile network is trusted', () {
      final result = CountryDetector.detect(
        const RegionHints(networkCountry: 'ae', timeZone: 'Asia/Karachi'),
      );
      expect(result.source, RegionSource.network);
      expect(result.isConfident, isTrue);
      expect(result.profile!.code, 'AE');
    });

    test('roaming: suggests where the phone is, offers the SIM country', () {
      final result = CountryDetector.detect(
        const RegionHints(simCountry: 'pk', networkCountry: 'ae'),
      );
      expect(result.source, RegionSource.roaming);
      expect(result.isConfident, isFalse);
      expect(result.profile!.code, 'AE');
      expect(result.alternatives.map((c) => c.code), ['PK']);
    });

    test('no SIM: each market time zone is a guess to check', () {
      const zones = {
        'Asia/Karachi': 'PK',
        'Asia/Dubai': 'AE',
        'Asia/Riyadh': 'SA',
        'Europe/London': 'GB',
        'Europe/Berlin': 'DE',
        'America/Chicago': 'US',
      };
      zones.forEach((zone, code) {
        final result = CountryDetector.detect(RegionHints(timeZone: zone));
        expect(result.source, RegionSource.timeZone, reason: zone);
        expect(result.isConfident, isFalse, reason: zone);
        expect(result.profile!.code, code, reason: zone);
      });
    });

    test('an unsupported SIM falls through to the time zone', () {
      final result = CountryDetector.detect(
        const RegionHints(simCountry: 'zz', timeZone: 'Asia/Karachi'),
      );
      expect(result.source, RegionSource.timeZone);
      expect(result.profile!.code, 'PK');
    });

    test('nothing known: no country is pre-selected', () {
      final result = CountryDetector.detect(
        const RegionHints(timeZone: 'UTC', localeLanguage: 'en'),
      );
      expect(result.source, RegionSource.unknown);
      expect(result.profile, isNull);
      expect(result.alternatives.map((c) => c.code), ['PK', 'AE', 'SA']);
    });

    test('a phone in a local language suggests that country first', () {
      final result = CountryDetector.detect(
        const RegionHints(localeLanguage: 'de', localeCountry: 'DE'),
      );
      expect(result.alternatives.map((c) => c.code), ['DE', 'PK', 'AE']);
    });

    test('an English phone locale says nothing about where it is', () {
      final result = CountryDetector.detect(
        const RegionHints(localeLanguage: 'en', localeCountry: 'GB'),
      );
      expect(result.alternatives.map((c) => c.code), ['PK', 'AE', 'SA']);
    });

    test('every mapped time zone points at a known country', () {
      for (final code in CountryDetector.timeZoneCountries.values) {
        expect(CountryProfile.byCode(code), isNotNull, reason: code);
      }
    });
  });

  group('CountryProfile defaults', () {
    test('Pakistan uses rupees, km and token tax', () {
      final pk = CountryProfile.byCode('pk')!;
      expect(pk.currencyCode, 'PKR');
      expect(pk.distanceUnit, DistanceUnit.km);
      expect(pk.efficiencyUnit, EfficiencyUnit.kmPerLitre);
    });

    test('UK and US use miles with their own MPG', () {
      expect(CountryProfile.byCode('GB')!.efficiencyUnit, EfficiencyUnit.mpgUk);
      expect(CountryProfile.byCode('US')!.efficiencyUnit, EfficiencyUnit.mpgUs);
      expect(CountryProfile.byCode('US')!.distanceUnit, DistanceUnit.mi);
    });

    test('every country names itself in all three languages', () {
      for (final country in CountryProfile.all) {
        final names = {
          for (final lang in ['en', 'ur', 'ar'])
            lookupAppLocalizations(Locale(lang)).country(country),
        };
        // Qatar is written the same in Urdu and Arabic.
        expect(
          names,
          hasLength(country.code == 'QA' ? 2 : 3),
          reason: country.code,
        );
      }
    });
  });
}
