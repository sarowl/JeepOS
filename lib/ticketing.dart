import 'dart:math';

const busRoutes = [
  BusRoute('M42', 'Union – Tech Park', 1400, 240, 3, [
    BusStop('Union Station Plaza', 0),
    BusStop('Central Market', 22),
    BusStop('Civic Center West', 48),
    BusStop('Waterfront Terminal', 64),
    BusStop('Tech Park North', 91),
  ]),
  BusRoute('M18', 'Cubao – Divisoria', 1500, 265, 2, [
    BusStop('Araneta Cubao Terminal', 0),
    BusStop('Aurora Blvd / Gilmore', 25),
    BusStop('España / Morayta', 51),
    BusStop('Quiapo Church', 74),
    BusStop('Divisoria Plaza', 96),
  ]),
  BusRoute('E05', 'EDSA Carousel', 1500, 300, 2, [
    BusStop('Monumento Carousel', 0),
    BusStop('North Avenue EDSA', 38),
    BusStop('Ortigas Station', 72),
    BusStop('Ayala One Terminal', 105),
    BusStop('PITX South Hub', 142),
  ]),
];

class BusStop {
  const BusStop(this.name, this.distance);

  final String name;
  final int distance; // Tenths of a kilometer from the first stop.

  String get label => '${kilometers(distance)} - $name';
}

class BusRoute {
  const BusRoute(
    this.code,
    this.name,
    this.baseFare,
    this.rate,
    this.defaultDestination,
    this.stops,
  );

  static const baseDistance = 40;

  final String code;
  final String name;
  final int baseFare;
  final int rate;
  final int defaultDestination;
  final List<BusStop> stops;

  String get label => '$code · $name';
}

class Shift {
  const Shift({
    required this.operatorId,
    required this.driver,
    required this.conductor,
    required this.plate,
    required this.route,
  });

  final String operatorId;
  final String driver;
  final String conductor;
  final String plate;
  final BusRoute route;
}

enum Discount {
  regular('Regular', 0),
  student('Student', 20),
  pwd('PWD', 20),
  senior('Senior', 20),
  special('Special Rate', 10);

  const Discount(this.label, this.percent);

  final String label;
  final int percent;
}

class Trip {
  const Trip(this.route, this.from, this.to, this.discount);

  final BusRoute route;
  final int from;
  final int to;
  final Discount discount;

  BusStop get boarding => route.stops[from];
  BusStop get destination => route.stops[to];
  String get label => '${boarding.name} → ${destination.name}';
  int get distance => (boarding.distance - destination.distance).abs();
  int get extraDistance => max(0, distance - BusRoute.baseDistance);
  int get fare {
    // Keep tenths of a cent through the discount, then round to whole cents.
    final fullFare = route.baseFare * 10 + extraDistance * route.rate;
    return (fullFare * (100 - discount.percent) + 500) ~/ 1000;
  }

  String get formula {
    final base = 'Base ${pesos(route.baseFare)}';
    final amount = extraDistance == 0
        ? '$base (first 4 km)'
        : '$base (4 km) + ${kilometers(extraDistance)} × ${pesos(route.rate)}';
    return discount == Discount.regular
        ? amount
        : '$amount · ${discount.percent}% off';
  }
}

String kilometers(int tenths) => '${(tenths / 10).toStringAsFixed(1)} km';
String pesos(int cents) => '₱${(cents / 100).toStringAsFixed(2)}';
