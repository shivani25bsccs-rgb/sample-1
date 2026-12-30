enum VisitStatus {
  planned,
  inProgress,
  completed,
  missed,
}

class FieldSalesCustomer {
  const FieldSalesCustomer({
    required this.id,
    required this.name,
    required this.address,
    required this.contactName,
    required this.phone,
  });

  final String id;
  final String name;
  final String address;
  final String contactName;
  final String phone;
}

class BeatStop {
  const BeatStop({
    required this.id,
    required this.customer,
    required this.plannedTime,
    required this.status,
  });

  final String id;
  final FieldSalesCustomer customer;
  final String plannedTime;
  final VisitStatus status;
}

class BeatRoute {
  const BeatRoute({
    required this.id,
    required this.name,
    required this.area,
    required this.stops,
  });

  final String id;
  final String name;
  final String area;
  final List<BeatStop> stops;

  int get completedStops =>
      stops.where((stop) => stop.status == VisitStatus.completed).length;

  double get completionPercentage =>
      stops.isEmpty ? 0 : completedStops / stops.length;
}
