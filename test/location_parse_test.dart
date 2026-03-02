import 'package:flutter_test/flutter_test.dart';
import 'package:peer_support_mlmv/model/location.dart';
import 'package:peer_support_mlmv/util/fpdart_ext.dart';

import 'util.dart';

void main() {
  group('Regions', () {
    final tests = {
      Region.Wellington: 'NZ WGN',
      Region.Auckland: 'NZ AUK',
      Region.Gisborne: 'NZ GIS',
      Region.Southland: 'NZ STL',
      Region.WestCoast: 'NZ WTC',
      Region.Marlborough: 'NZ MBH',
      Region.Canterbury: "NZ CAN",
    };

    for (final region in tests.keys) {
      final code = tests[region]!;
      test('should parse $code into $region', () {
        expectT<TryParseLocationResponse>(tryParseLocation(code), Ok(region));
      });
    }
  });

  group('Cities', () {
    final cities = {
      City.Christchurch: "NZ CAN CHC",
      City.Tauranga: "NZ BOP TRG",
      City.LowerHutt: "NZ WGN LYJ",
      City.PalmerstonNorth: "NZ MWT PMR",
      City.Hamilton: "NZ WKO HLZ",
      City.NewPlymouth: "NZ TKI NPL",
    };

    for (final city in cities.keys) {
      final code = cities[city]!;
      test('should parse $code into $city', () {
        expectT<TryParseLocationResponse>(tryParseLocation(code), Ok(city));
      });
    }
  });

  group('Failures', () {
    final badCodes = [
      "NZ",
      "AU ALK",
      "NZ ALK ALK",
      "NZ ALK ALK ALK",
      "NZ CHC",
      "CHC",
      "ALK",
      "NZ WLG"
          "",
      "NOTHING",
    ];

    for (final code in badCodes) {
      test('should fail to parse $code', () {
        expectT<Location?>(tryParseLocation(code).toNullable(), null);
      });
    }
  });
}
