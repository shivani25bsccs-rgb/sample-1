import 'package:flutter/material.dart';

import 'data/beat_repository.dart';
import 'models/beat_models.dart';

class FieldSalesBeatApp extends StatelessWidget {
  const FieldSalesBeatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FieldSales Beat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B87)),
      ),
      home: const FieldSalesBeatShell(),
    );
  }
}

class FieldSalesBeatShell extends StatefulWidget {
  const FieldSalesBeatShell({super.key});

  @override
  State<FieldSalesBeatShell> createState() => _FieldSalesBeatShellState();
}

class _FieldSalesBeatShellState extends State<FieldSalesBeatShell> {
  final BeatRepository _repository = const BeatRepository();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final routes = _repository.getRoutes();
    final screens = [
      _TodayBeatView(route: routes.first),
      const _VisitListPlaceholder(),
      const _CustomerPlaceholder(),
      const _ProfilePlaceholder(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Visits',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Customers',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _TodayBeatView extends StatelessWidget {
  const _TodayBeatView({required this.route});

  final BeatRoute route;

  @override
  Widget build(BuildContext context) {
    final progress = route.completionPercentage;

    return Scaffold(
      appBar: AppBar(title: const Text('Today’s Beat')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(route.name, style: Theme.of(context).textTheme.titleLarge),
                  Text(route.area),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 8),
                  Text(
                    '${route.completedStops}/${route.stops.length} stops completed',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('Planned stops', style: Theme.of(context).textTheme.titleMedium),
          ...route.stops.map(
            (stop) => Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(stop.plannedTime)),
                title: Text(stop.customer.name),
                subtitle: Text(stop.customer.address),
                trailing: Text(_statusLabel(stop.status)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(VisitStatus status) {
    switch (status) {
      case VisitStatus.planned:
        return 'Planned';
      case VisitStatus.inProgress:
        return 'In progress';
      case VisitStatus.completed:
        return 'Completed';
      case VisitStatus.missed:
        return 'Missed';
    }
  }
}

class _VisitListPlaceholder extends StatelessWidget {
  const _VisitListPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: SizedBox(),
      ),
      body: Center(child: Text('Visit workflow foundation')),
    );
  }
}

class _CustomerPlaceholder extends StatelessWidget {
  const _CustomerPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: SizedBox(),
      ),
      body: Center(child: Text('Customer directory foundation')),
    );
  }
}

class _ProfilePlaceholder extends StatelessWidget {
  const _ProfilePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: SizedBox(),
      ),
      body: Center(child: Text('Field agent profile foundation')),
    );
  }
}
