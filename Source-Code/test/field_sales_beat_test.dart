import 'package:dogparksnear/field_sales_beat/data/beat_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('beat repository provides routes with completion metrics', () {
    final routes = const BeatRepository().getRoutes();

    expect(routes, isNotEmpty);
    expect(routes.first.completedStops, 1);
    expect(routes.first.completionPercentage, closeTo(1 / 3, 0.001));
  });
}
