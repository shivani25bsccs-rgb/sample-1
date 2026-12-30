import '../models/beat_models.dart';

class BeatRepository {
  const BeatRepository();

  List<BeatRoute> getRoutes() {
    const customers = [
      FieldSalesCustomer(
        id: 'customer-1',
        name: 'Greenway Retail',
        address: '12 Market Road',
        contactName: 'Neha Rao',
        phone: '+91 98765 43210',
      ),
      FieldSalesCustomer(
        id: 'customer-2',
        name: 'Metro Grocers',
        address: '88 Central Avenue',
        contactName: 'Arjun Singh',
        phone: '+91 98765 43211',
      ),
      FieldSalesCustomer(
        id: 'customer-3',
        name: 'Corner Express',
        address: '4 Lake View Street',
        contactName: 'Priya Menon',
        phone: '+91 98765 43212',
      ),
    ];

    return [
      const BeatRoute(
        id: 'beat-1',
        name: 'North Market Beat',
        area: 'North Zone',
        stops: [
          BeatStop(
            id: 'stop-1',
            customer: customers[0],
            plannedTime: '09:30',
            status: VisitStatus.completed,
          ),
          BeatStop(
            id: 'stop-2',
            customer: customers[1],
            plannedTime: '11:00',
            status: VisitStatus.inProgress,
          ),
          BeatStop(
            id: 'stop-3',
            customer: customers[2],
            plannedTime: '14:30',
            status: VisitStatus.planned,
          ),
        ],
      ),
    ];
  }
}
