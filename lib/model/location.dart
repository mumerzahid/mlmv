import 'package:fpdart/fpdart.dart';
import 'package:peer_support_mlmv/l10n/util.dart';
import 'package:peer_support_mlmv/util/fpdart_ext.dart';

///Notice this structure.
///Mixture of enums and sealed classes.
///Very type safe.
sealed class Location {
  const Location();

  ///Value shown in the UI
  String getLabel(AppLocalizations l10n);

  ///Value stored in the database
  String get locode;
}

enum Region implements Location, Comparable<Region> {
  Northland("NTL", -35.4),
  Auckland("AUK", -36.9),
  Waikato("WKO", -37.8),
  BayOfPlenty("BOP", -37.9),
  Gisborne("GIS", -38.7),
  HawkesBay("HKB", -39.4),
  Taranaki("TKI", -39.3),
  ManawatuWhanganui("MWT", -39.8),
  Wellington("WGN", -41.1),
  Tasman("TAS", -41.5),
  Marlborough("MBH", -41.6),
  WestCoast("WTC", -42.5),
  Canterbury("CAN", -43.6),
  Otago("OTA", -45.4),
  Southland("STL", -46.4),
  Nelson("NSN", -41.3);

  const Region(this.code, this.latitude);
  final String code;
  final num latitude;

  @override
  int compareTo(Region other) => -latitude.compareTo(other.latitude);

  @override
  String getLabel(AppLocalizations l10n) => switch (this) {
        Northland => l10n.northland,
        Auckland => l10n.auckland,
        Waikato => l10n.waikato,
        BayOfPlenty => l10n.bay_of_plenty,
        Gisborne => l10n.gisborne,
        HawkesBay => l10n.hawkes_bay,
        Taranaki => l10n.taranaki,
        ManawatuWhanganui => l10n.manawatu_whanganui,
        Wellington => l10n.wellington,
        Tasman => l10n.tasman,
        Marlborough => l10n.marlborough,
        WestCoast => l10n.west_coast,
        Canterbury => l10n.canterbury,
        Otago => l10n.otago,
        Southland => l10n.southland,
        Nelson => l10n.nelson,
      };

  @override
  String get locode => "NZ $code";

  ///Cities in this region
  List<City> get cities =>
      City.values.where((city) => city.region == this).toList();

  static Region? tryFromCode(String code) {
    return Region.values.where((region) => region.code == code).firstOrNull;
  }
}

enum City implements Location, Comparable<City> {
  Christchurch("CHC", Region.Canterbury),
  AucklandCity("AKL", Region.Auckland),
  NelsonCity("NSN", Region.Nelson),
  WellingtonCity("WLG", Region.Wellington),
  NewPlymouth("NPL", Region.Taranaki),
  HibiscusCoast("HBC", Region.Auckland),
  Porirua("PRR", Region.Wellington),
  Napier("NPE", Region.HawkesBay),
  PalmerstonNorth("PMR", Region.ManawatuWhanganui),
  LowerHutt("LYJ", Region.Wellington),
  Tauranga("TRG", Region.BayOfPlenty),
  Dunedin("DUD", Region.Otago),
  Hamilton("HLZ", Region.Waikato);

  const City(this.code, this.region);
  final String code;
  final Region region;

  @override
  int compareTo(City other) => name.compareTo(other.name);

  @override
  String getLabel(AppLocalizations l10n) => switch (this) {
        Christchurch => l10n.christchurch,
        AucklandCity => l10n.auckland_city,
        NelsonCity => l10n.nelson_city,
        WellingtonCity => l10n.wellington_city,
        NewPlymouth => l10n.new_plymouth,
        HibiscusCoast => l10n.hibiscus_coast,
        Porirua => l10n.porirua,
        Napier => l10n.napier,
        PalmerstonNorth => l10n.palmerston_north,
        LowerHutt => l10n.lower_hutt,
        Tauranga => l10n.tauranga,
        Dunedin => l10n.dunedin,
        Hamilton => l10n.hamilton,
      };

  @override
  String get locode => "NZ ${region.code} $code";

  static City? tryFromCode(String code) {
    return City.values.where((city) => city.code == code).firstOrNull;
  }
}

enum ParseLocodeError {
  countryNotNZ,
  invalidRegionFormat,
  invalidCityFormat,
  missingRegion,
  mismatchedCityRegion,
  empty
}

typedef TryParseLocationResponse = Either<ParseLocodeError, Location>;

///Tries to parse a location from a unlocode
///See test/location_parse_test.dart for examples
///https://en.wikipedia.org/wiki/ISO_3166-2:NZ for regions
///See https://service.unece.org/trade/locode/nz.htm for cities
TryParseLocationResponse tryParseLocation(String unlocode) {
  //extend
  final elements = unlocode.split(" ");

  if (elements.isEmpty) {
    return const Err(ParseLocodeError.empty);
  }

  final countryCode = elements[0];

  //must be in NZ
  if (countryCode != "NZ") {
    return const Err(ParseLocodeError.countryNotNZ);
  }

  //must have a region
  if (elements.length < 2) {
    return const Err(ParseLocodeError.missingRegion);
  }

  final region = Region.tryFromCode(elements[1]);

  //region must be valid
  if (region == null) {
    return const Err(ParseLocodeError.invalidRegionFormat);
  }

  //if there is no city, return the region
  if (elements.length < 3) {
    return Ok(region);
  } else {
    final city = City.tryFromCode(elements[2]);

    //city must be valid
    if (city == null) {
      return const Err(ParseLocodeError.invalidCityFormat);
    } else {
      //if city exists, region must match our definitions
      if (region != city.region) {
        return const Err(ParseLocodeError.mismatchedCityRegion);
      } else {
        return Ok(city);
      }
    }
  }
}
