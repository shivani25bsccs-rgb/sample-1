import 'package:flutter/material.dart';

import 'auth/auth_models.dart';
import 'data/beat_repository.dart';
import 'models/beat_models.dart';

const _blue = Color(0xFF176B87);
const _blueDark = Color(0xFF0B4F6C);
const _blueSoft = Color(0xFFEAF5FA);
const _ink = Color(0xFF17324D);
const _muted = Color(0xFF668096);
const _surface = Color(0xFFF4F8FB);
const _border = Color(0xFFDDE8EF);

class FieldSalesBeatApp extends StatelessWidget {
  const FieldSalesBeatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FieldSales Beat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _surface,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _blue,
          primary: _blue,
          surface: Colors.white,
          onSurface: _ink,
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            color: _ink,
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
          ),
          titleLarge: TextStyle(
            color: _ink,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: TextStyle(
            color: _ink,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          bodyMedium: TextStyle(color: _ink, fontSize: 14),
          bodySmall: TextStyle(color: _muted, fontSize: 12),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: _ink,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: _ink,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
            side: BorderSide(color: _border),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: _blueSoft,
          elevation: 8,
          shadowColor: _ink.withValues(alpha: 0.08),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              color: selected ? _blue : _muted,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? _blue : _muted,
              size: 24,
            );
          }),
        ),
      ),
      home: const FieldSalesBeatShell(),
    );
  }
}

class FieldSalesBeatShell extends StatefulWidget {
  const FieldSalesBeatShell({
    super.key,
    this.user,
    this.onLogout,
  });

  final FieldSalesAuthUser? user;
  final VoidCallback? onLogout;

  @override
  State<FieldSalesBeatShell> createState() => _FieldSalesBeatShellState();
}

class _FieldSalesBeatShellState extends State<FieldSalesBeatShell> {
  final BeatRepository _repository = const BeatRepository();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final route = _repository.getRoutes().first;
    final isManager =
        widget.user?.role == FieldSalesRole.manager;
    final items = [
      (icon: Icons.route_outlined, active: Icons.route, label: 'Today'),
      (
        icon: Icons.checklist_outlined,
        active: Icons.checklist,
        label: 'Visits',
      ),
      (
        icon: Icons.storefront_outlined,
        active: Icons.storefront,
        label: 'Customers',
      ),
      if (isManager)
        (
          icon: Icons.groups_outlined,
          active: Icons.groups,
          label: 'Team',
        ),
      (icon: Icons.person_outline, active: Icons.person, label: 'Profile'),
    ];
    final screens = [
      _TodayBeatView(route: route),
      _VisitsView(route: route),
      const _CustomersView(),
      if (isManager) const _TeamView(),
      _ProfileView(user: widget.user, onLogout: widget.onLogout),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;
        final content = IndexedStack(
          index: _selectedIndex,
          children: screens,
        );

        if (isDesktop) {
          return Row(
            children: [
              _DesktopNavigation(
                selectedIndex: _selectedIndex,
                onSelect: (index) => setState(() => _selectedIndex = index),
                isManager: isManager,
              ),
              Expanded(child: content),
            ],
          );
        }

        return Scaffold(
          body: content,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            destinations: [
              for (final item in items)
                NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.active),
                  label: item.label,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation({
    required this.selectedIndex,
    required this.onSelect,
    required this.isManager,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool isManager;

  @override
  Widget build(BuildContext context) {
    final items = [
      (icon: Icons.route_outlined, active: Icons.route, label: 'Today'),
      (
        icon: Icons.checklist_outlined,
        active: Icons.checklist,
        label: 'Visits',
      ),
      (
        icon: Icons.storefront_outlined,
        active: Icons.storefront,
        label: 'Customers',
      ),
      if (isManager)
        (
          icon: Icons.groups_outlined,
          active: Icons.groups,
          label: 'Team',
        ),
      (icon: Icons.person_outline, active: Icons.person, label: 'Profile'),
    ];

    return Container(
      width: 248,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: _border)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 28, 24, 30),
              child: Row(
                children: [
                  _BrandMark(),
                  SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FieldSales',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'BEAT',
                        style: TextStyle(
                          color: _blue,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            for (var i = 0; i < items.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 3,
                ),
                child: Material(
                  color: i == selectedIndex ? _blueSoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onSelect(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            i == selectedIndex
                                ? items[i].active
                                : items[i].icon,
                            color: i == selectedIndex ? _blue : _muted,
                          ),
                          const SizedBox(width: 14),
                          Text(
                            items[i].label,
                            style: TextStyle(
                              color: i == selectedIndex ? _blue : _muted,
                              fontWeight: i == selectedIndex
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.all(20),
              child: _SyncCard(),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_blue, _blueDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: _blue.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: const Icon(Icons.route, color: Colors.white, size: 24),
    );
  }
}

class _TodayBeatView extends StatefulWidget {
  const _TodayBeatView({required this.route});

  final BeatRoute route;

  @override
  State<_TodayBeatView> createState() => _TodayBeatViewState();
}

class _TodayBeatViewState extends State<_TodayBeatView> {
  int _chartPeriod = 7;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;
    final route = widget.route;

    return Scaffold(
      appBar: _buildAppBar(context),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Good morning, Alex',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Your beat is ready. Keep every customer interaction moving.',
                    style: TextStyle(color: _muted, fontSize: 14),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Performance overview',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: isWide ? 4 : 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: isWide ? 1.55 : 1.45,
                    children: const [
                      _DashboardMetricCard(
                        label: 'Total retailers',
                        value: '128',
                        trend: '+8 this month',
                        icon: Icons.storefront_outlined,
                        tone: _blue,
                      ),
                      _DashboardMetricCard(
                        label: "Today's visits",
                        value: '12',
                        trend: '3 remaining',
                        icon: Icons.route,
                        tone: Color(0xFF5B67D9),
                      ),
                      _DashboardMetricCard(
                        label: 'Completed visits',
                        value: '9',
                        trend: '75% of today',
                        icon: Icons.check_circle_outline,
                        tone: Color(0xFF278A68),
                      ),
                      _DashboardMetricCard(
                        label: 'Pending visits',
                        value: '3',
                        trend: 'Next 11:30 AM',
                        icon: Icons.pending_actions_outlined,
                        tone: Color(0xFFE89B31),
                      ),
                      _DashboardMetricCard(
                        label: 'Total orders',
                        value: '86',
                        trend: '+12 today',
                        icon: Icons.receipt_long_outlined,
                        tone: Color(0xFF7C58C7),
                      ),
                      _DashboardMetricCard(
                        label: 'Daily sales',
                        value: '₹48.6K',
                        trend: '+14.2%',
                        icon: Icons.payments_outlined,
                        tone: Color(0xFF278A68),
                      ),
                      _DashboardMetricCard(
                        label: 'Monthly sales',
                        value: '₹9.84L',
                        trend: '+9.8%',
                        icon: Icons.monitoring_outlined,
                        tone: _blue,
                      ),
                      _DashboardMetricCard(
                        label: 'Target achievement',
                        value: '82%',
                        trend: '₹1.16L to target',
                        icon: Icons.flag_outlined,
                        tone: Color(0xFFE89B31),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _SalesChartCard(
                            period: _chartPeriod,
                            onPeriodChanged: (period) =>
                                setState(() => _chartPeriod = period),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          flex: 2,
                          child: _TargetAchievementCard(),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _SalesChartCard(
                          period: _chartPeriod,
                          onPeriodChanged: (period) =>
                              setState(() => _chartPeriod = period),
                        ),
                        const SizedBox(height: 14),
                        const _TargetAchievementCard(),
                      ],
                    ),
                  const SizedBox(height: 26),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _RouteHero(route: route)),
                        const SizedBox(width: 18),
                        const Expanded(
                          child: Column(
                            children: [
                              _MetricCard(
                                label: 'Completed',
                                value: '1',
                                icon: Icons.check_circle_outline,
                                tone: Color(0xFF278A68),
                              ),
                              SizedBox(height: 12),
                              _MetricCard(
                                label: 'Remaining',
                                value: '2',
                                icon: Icons.schedule,
                                tone: Color(0xFFE89B31),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _RouteHero(route: route),
                        const SizedBox(height: 14),
                        const Row(
                          children: [
                            Expanded(
                              child: _MetricCard(
                                label: 'Completed',
                                value: '1',
                                icon: Icons.check_circle_outline,
                                tone: Color(0xFF278A68),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: _MetricCard(
                                label: 'Remaining',
                                value: '2',
                                icon: Icons.schedule,
                                tone: Color(0xFFE89B31),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  const SizedBox(height: 26),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Today’s route',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.arrow_forward, size: 17),
                        label: const Text('View visits'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (isWide)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisExtent: 176,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                      ),
                      itemCount: route.stops.length,
                      itemBuilder: (_, index) =>
                          _StopCard(stop: route.stops[index]),
                    )
                  else
                    Column(
                      children: [
                        for (final stop in route.stops) ...[
                          _StopCard(stop: stop),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      titleSpacing: 20,
      title: const Row(
        children: [
          _BrandMark(),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FieldSales Beat',
                style: TextStyle(
                  color: _ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Field operations',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () {},
          icon: const Icon(Icons.notifications_outlined),
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}

class _DashboardMetricCard extends StatelessWidget {
  const _DashboardMetricCard({
    required this.label,
    required this.value,
    required this.trend,
    required this.icon,
    required this.tone,
  });

  final String label;
  final String value;
  final String trend;
  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: tone, size: 18),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: _ink,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            trend,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: tone,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SalesChartCard extends StatefulWidget {
  const _SalesChartCard({
    required this.period,
    required this.onPeriodChanged,
  });

  final int period;
  final ValueChanged<int> onPeriodChanged;

  @override
  State<_SalesChartCard> createState() => _SalesChartCardState();
}

class _SalesChartCardState extends State<_SalesChartCard> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final values = widget.period == 7
        ? const [28.0, 42.0, 36.0, 58.0, 49.0, 67.0, 61.0]
        : const [22.0, 31.0, 38.0, 35.0, 52.0, 46.0, 63.0];
    final labels = widget.period == 7
        ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
        : const ['W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7'];
    final selected = _selectedIndex == null ? null : values[_selectedIndex!];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sales performance',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Tap a bar to inspect the value',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 7, label: Text('7D')),
                  ButtonSegment(value: 30, label: Text('30D')),
                ],
                selected: {widget.period},
                onSelectionChanged: (selection) {
                  setState(() => _selectedIndex = null);
                  widget.onPeriodChanged(selection.first);
                },
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 190,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < values.length; i++)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(
                        () => _selectedIndex = i,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            _selectedIndex == i
                                ? '₹${values[i].round()}K'
                                : '',
                            style: const TextStyle(
                              color: _blue,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            height: values[i] * 1.7,
                            margin: const EdgeInsets.symmetric(horizontal: 7),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _selectedIndex == i
                                    ? [_blueDark, _blue]
                                    : [
                                        _blue.withValues(alpha: 0.48),
                                        _blue.withValues(alpha: 0.78),
                                      ],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            labels[i],
                            style: TextStyle(
                              color: _selectedIndex == i ? _blue : _muted,
                              fontSize: 11,
                              fontWeight: _selectedIndex == i
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (selected != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Selected sales: ₹${selected.round()}K',
                style: const TextStyle(
                  color: _blue,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TargetAchievementCard extends StatelessWidget {
  const _TargetAchievementCard();

  @override
  Widget build(BuildContext context) {
    const achievement = 82.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Target achievement',
            style: TextStyle(
              color: _ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Monthly sales target',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
          const SizedBox(height: 22),
          Center(
            child: SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: CircularProgressIndicator(
                      value: achievement / 100,
                      strokeWidth: 14,
                      backgroundColor: _blueSoft,
                      valueColor: const AlwaysStoppedAnimation(_blue),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${achievement.round()}%',
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text(
                        'achieved',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Achieved', style: TextStyle(color: _muted)),
              Text(
                '₹9.84L',
                style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Remaining', style: TextStyle(color: _muted)),
              Text(
                '₹1.16L',
                style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RouteHero extends StatelessWidget {
  const _RouteHero({required this.route});

  final BeatRoute route;

  @override
  Widget build(BuildContext context) {
    final progress = route.completionPercentage;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_blue, _blueDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _blue.withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.route, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      route.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      route.area,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'ACTIVE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(progress * 100).round()}% complete',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${route.completedStops}/${route.stops.length} stops',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: () {},
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _blue,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            icon: const Icon(Icons.navigation_outlined, size: 18),
            label: const Text('Start next visit'),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.tone,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: tone),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(label, style: const TextStyle(color: _muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({required this.stop});

  final BeatStop stop;

  @override
  Widget build(BuildContext context) {
    final status = _statusDetails(stop.status);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: status.color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(status.icon, color: status.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.customer.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      stop.customer.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Text(
                stop.plannedTime,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: status.color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  status.label,
                  style: TextStyle(
                    color: status.color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Open visit',
                onPressed: () {},
                icon: const Icon(Icons.arrow_forward_ios, size: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  ({String label, Color color, IconData icon}) _statusDetails(
    VisitStatus status,
  ) {
    switch (status) {
      case VisitStatus.planned:
        return (
          label: 'Planned',
          color: _blue,
          icon: Icons.schedule_outlined,
        );
      case VisitStatus.inProgress:
        return (
          label: 'In progress',
          color: const Color(0xFFE89B31),
          icon: Icons.play_circle_outline,
        );
      case VisitStatus.completed:
        return (
          label: 'Completed',
          color: const Color(0xFF278A68),
          icon: Icons.check_circle_outline,
        );
      case VisitStatus.missed:
        return (
          label: 'Missed',
          color: const Color(0xFFB84A39),
          icon: Icons.cancel_outlined,
        );
    }
  }
}

class _VisitsView extends StatelessWidget {
  const _VisitsView({required this.route});

  final BeatRoute route;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Visits')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'All planned visits',
            style: TextStyle(
              color: _ink,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Review, start, and complete customer visits.',
            style: TextStyle(color: _muted),
          ),
          const SizedBox(height: 20),
          for (final stop in route.stops) ...[
            _StopCard(stop: stop),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _CustomersView extends StatelessWidget {
  const _CustomersView();

  @override
  Widget build(BuildContext context) {
    final customers = const BeatRepository().getRoutes().first.stops
        .map((stop) => stop.customer)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Customer directory',
            style: TextStyle(
              color: _ink,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          for (final customer in customers) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: _blueSoft,
                    foregroundColor: _blue,
                    child: Icon(Icons.storefront),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.name,
                          style: const TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          customer.address,
                          style: const TextStyle(color: _muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Call customer',
                    onPressed: () {},
                    icon: const Icon(Icons.call_outlined, color: _blue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({required this.user, required this.onLogout});

  final FieldSalesAuthUser? user;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _border),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 34,
                  backgroundColor: _blue,
                  child: Text(
                    'AR',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.name ?? 'Field Sales User',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  user?.role.label ?? 'Field Sales',
                  style: const TextStyle(color: _muted),
                ),
                if (user != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    user!.email,
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          const _SettingsTile(
            icon: Icons.sync,
            title: 'Sync data',
            subtitle: 'Last synced just now',
          ),
          const _SettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Visit reminders and alerts',
          ),
          const _SettingsTile(
            icon: Icons.help_outline,
            title: 'Help & support',
            subtitle: 'Get assistance from your team',
          ),
          if (onLogout != null)
            FilledButton.icon(
              onPressed: onLogout,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFB84A39),
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
            ),
        ],
      ),
    );
  }
}

class _TeamView extends StatelessWidget {
  const _TeamView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Team')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Text(
            'Team performance',
            style: TextStyle(
              color: _ink,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Manager-only view for reviewing field execution.',
            style: TextStyle(color: _muted),
          ),
          SizedBox(height: 20),
          _SettingsTile(
            icon: Icons.person_outline,
            title: 'Alex Rivera',
            subtitle: 'Sales Executive • 1 of 3 visits completed',
          ),
          _SettingsTile(
            icon: Icons.person_outline,
            title: 'Sam Patel',
            subtitle: 'Sales Executive • 2 of 4 visits completed',
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _blueSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: _blue),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: _muted),
        ],
      ),
    );
  }
}

class _SyncCard extends StatelessWidget {
  const _SyncCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _blueSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Icon(Icons.cloud_done_outlined, color: _blue, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All data synced',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Updated just now',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
