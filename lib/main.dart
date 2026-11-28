import 'package:flutter/material.dart';

void main() => runApp(const CampusFlowApp());

class CampusFlowApp extends StatelessWidget {
  const CampusFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF087F78);
    return MaterialApp(
      title: 'CampusFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF4F8F7),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF4F8F7),
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: Color(0xFF142E39),
            fontWeight: FontWeight.w800,
            fontSize: 21,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFFE5EEEB)),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFD8F2EB),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w800
                  : FontWeight.w600,
            ),
          ),
        ),
      ),
      home: const LiftDashboardShell(),
    );
  }
}

enum LiftDirection { up, down, idle }

class LiftInfo {
  const LiftInfo({
    required this.name,
    required this.floor,
    required this.direction,
    required this.updated,
  });

  final String name;
  final int floor;
  final LiftDirection direction;
  final String updated;

  LiftInfo copyWith({int? floor, LiftDirection? direction, String? updated}) =>
      LiftInfo(
        name: name,
        floor: floor ?? this.floor,
        direction: direction ?? this.direction,
        updated: updated ?? this.updated,
      );
}

class FloorQueue {
  const FloorQueue({
    required this.floor,
    required this.name,
    required this.up,
    required this.down,
  });

  final int floor;
  final String name;
  final int up;
  final int down;
  int get total => up + down;
}

class LiftDashboardShell extends StatefulWidget {
  const LiftDashboardShell({super.key});

  @override
  State<LiftDashboardShell> createState() => _LiftDashboardShellState();
}

class _LiftDashboardShellState extends State<LiftDashboardShell> {
  int _page = 0;
  int _updates = 0;
  int _selectedFloor = 0;

  List<LiftInfo> get _lifts {
    const initial = [
      (2, LiftDirection.up),
      (4, LiftDirection.down),
      (0, LiftDirection.idle),
      (1, LiftDirection.up),
      (3, LiftDirection.idle),
      (5, LiftDirection.down),
    ];
    return List.generate(6, (index) {
      final (floor, direction) = initial[index];
      final movedFloor =
          (floor + (_updates == 0 ? 0 : (_updates + index) % 2)) % 6;
      final movedDirection = _updates == 0
          ? direction
          : LiftDirection.values[(direction.index + _updates + index) % 3];
      return LiftInfo(
        name: 'Lift ${index + 1}',
        floor: movedFloor,
        direction: movedDirection,
        updated: _updates == 0 ? '2 min ago' : 'just now',
      );
    });
  }

  List<FloorQueue> get _queues => List.generate(6, (floor) {
    const upCounts = [8, 5, 3, 7, 2, 1];
    const downCounts = [4, 3, 6, 2, 5, 1];
    final up = (upCounts[floor] + (_updates + floor) % 3) % 12;
    final down = (downCounts[floor] + (_updates * 2 + floor) % 2) % 10;
    return FloorQueue(
      floor: floor,
      name: floor == 0 ? 'Ground floor' : 'Floor $floor',
      up: up,
      down: down,
    );
  });

  int get _waiting => _queues.fold(0, (sum, queue) => sum + queue.total);
  int get _moving =>
      _lifts.where((lift) => lift.direction != LiftDirection.idle).length;

  void _simulateUpdate() {
    setState(() => _updates++);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sample dashboard data refreshed.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      OverviewPage(
        lifts: _lifts,
        queues: _queues,
        waiting: _waiting,
        moving: _moving,
        onViewLifts: () => setState(() => _page = 1),
        onViewQueues: () => setState(() => _page = 2),
        onRefresh: _simulateUpdate,
      ),
      LiftsPage(lifts: _lifts, onRefresh: _simulateUpdate),
      QueuesPage(
        queues: _queues,
        selectedFloor: _selectedFloor,
        onFloorChanged: (floor) => setState(() => _selectedFloor = floor),
        onRefresh: _simulateUpdate,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(.025, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(key: ValueKey(_page), child: pages[_page]),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _page,
        onDestinationSelected: (index) => setState(() => _page = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.elevator_outlined),
            selectedIcon: Icon(Icons.elevator_rounded),
            label: 'Lifts',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Queues',
          ),
        ],
      ),
    );
  }
}

class OverviewPage extends StatelessWidget {
  const OverviewPage({
    super.key,
    required this.lifts,
    required this.queues,
    required this.waiting,
    required this.moving,
    required this.onViewLifts,
    required this.onViewQueues,
    required this.onRefresh,
  });

  final List<LiftInfo> lifts;
  final List<FloorQueue> queues;
  final int waiting;
  final int moving;
  final VoidCallback onViewLifts;
  final VoidCallback onViewQueues;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CustomScrollView(
      key: const PageStorageKey('overview'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          sliver: SliverList.list(
            children: [
              _TopBar(onRefresh: onRefresh),
              const SizedBox(height: 22),
              Text(
                'Central Block',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF173542),
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Floor-wise Lift Queue Monitoring',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 17),
              _OverviewHero(
                liftCount: lifts.length,
                moving: moving,
                waiting: waiting,
              ),
              const SizedBox(height: 21),
              _SectionTitle(
                title: 'Lift status',
                subtitle: 'Current floor across all six lifts',
                action: TextButton(
                  onPressed: onViewLifts,
                  child: const Text('See all'),
                ),
              ),
              const SizedBox(height: 10),
              ...lifts
                  .take(3)
                  .map(
                    (lift) => Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: LiftRowCard(lift: lift, compact: true),
                    ),
                  ),
              const SizedBox(height: 10),
              _SectionTitle(
                title: 'Lobby queues',
                subtitle: 'People waiting by direction',
                action: TextButton(
                  onPressed: onViewQueues,
                  child: const Text('View queues'),
                ),
              ),
              const SizedBox(height: 10),
              _QueuePeek(queues: queues.take(2).toList()),
              const SizedBox(height: 16),
              const _DemoNotice(),
            ],
          ),
        ),
      ],
    );
  }
}

class LiftsPage extends StatelessWidget {
  const LiftsPage({super.key, required this.lifts, required this.onRefresh});
  final List<LiftInfo> lifts;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    key: const PageStorageKey('lifts'),
    physics: const AlwaysScrollableScrollPhysics(),
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        sliver: SliverList.list(
          children: [
            _TopBar(onRefresh: onRefresh),
            const SizedBox(height: 24),
            Text(
              'All lifts',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: const Color(0xFF173542),
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Floor, direction and most recent update',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: Colors.blueGrey),
            ),
            const SizedBox(height: 16),
            for (final lift in lifts)
              Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: LiftRowCard(lift: lift),
              ),
            const SizedBox(height: 5),
            const _DemoNotice(),
          ],
        ),
      ),
    ],
  );
}

class QueuesPage extends StatelessWidget {
  const QueuesPage({
    super.key,
    required this.queues,
    required this.selectedFloor,
    required this.onFloorChanged,
    required this.onRefresh,
  });

  final List<FloorQueue> queues;
  final int selectedFloor;
  final ValueChanged<int> onFloorChanged;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final selected = queues.firstWhere(
      (q) => q.floor == selectedFloor,
      orElse: () => queues.first,
    );
    return CustomScrollView(
      key: const PageStorageKey('queues'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          sliver: SliverList.list(
            children: [
              _TopBar(onRefresh: onRefresh),
              const SizedBox(height: 24),
              Text(
                'Lobby queues',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF173542),
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Check the Up and Down lines at each floor',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: Colors.blueGrey),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: queues
                    .map(
                      (queue) => ChoiceChip(
                        label: Text(queue.name),
                        selected: queue.floor == selectedFloor,
                        onSelected: (_) => onFloorChanged(queue.floor),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 17),
              _SelectedFloorCard(queue: selected),
              const SizedBox(height: 22),
              _SectionTitle(
                title: 'Every floor',
                subtitle: 'Queue totals at a glance',
              ),
              const SizedBox(height: 10),
              ...queues.map(
                (queue) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _FloorSummaryRow(
                    queue: queue,
                    selected: queue.floor == selectedFloor,
                    onTap: () => onFloorChanged(queue.floor),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              const _DemoNotice(),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onRefresh});
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        height: 44,
        width: 44,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF18A88E), Color(0xFF087F78)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Icon(Icons.elevator_rounded, color: Colors.white),
      ),
      const SizedBox(width: 11),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CAMPUSFLOW',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: const Color(0xFF087F78),
                letterSpacing: 1.4,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Lift monitor',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF173542),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      IconButton.filledTonal(
        tooltip: 'Refresh sample data',
        onPressed: onRefresh,
        icon: const Icon(Icons.refresh_rounded),
      ),
    ],
  );
}

class _OverviewHero extends StatelessWidget {
  const _OverviewHero({
    required this.liftCount,
    required this.moving,
    required this.waiting,
  });
  final int liftCount;
  final int moving;
  final int waiting;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF087F78), Color(0xFF16485A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(26),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.apartment_rounded,
              color: Colors.white70,
              size: 19,
            ),
            const SizedBox(width: 7),
            const Expanded(
              child: Text(
                'CHRIST University · Central Block',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'SAMPLE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .6,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 19),
        Text(
          'Movement at a glance',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            _HeroNumber(value: '$liftCount', label: 'Lifts'),
            _HeroNumber(value: '$moving', label: 'Moving'),
            _HeroNumber(value: '$waiting', label: 'Waiting'),
          ],
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            const Icon(Icons.schedule_rounded, size: 15, color: Colors.white70),
            const SizedBox(width: 6),
            const Text(
              'Last updated just now',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const Spacer(),
            const Icon(Icons.circle, size: 8, color: Color(0xFF76E0B5)),
            const SizedBox(width: 6),
            const Text(
              'Preview',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _HeroNumber extends StatelessWidget {
  const _HeroNumber({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w900),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    ),
  );
}

class LiftRowCard extends StatelessWidget {
  const LiftRowCard({super.key, required this.lift, this.compact = false});
  final LiftInfo lift;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (label, icon, tint) = switch (lift.direction) {
      LiftDirection.up => (
        'Going up',
        Icons.arrow_upward_rounded,
        const Color(0xFF078B73),
      ),
      LiftDirection.down => (
        'Going down',
        Icons.arrow_downward_rounded,
        const Color(0xFF3C78A3),
      ),
      LiftDirection.idle => (
        'Idle',
        Icons.pause_rounded,
        const Color(0xFF71828A),
      ),
    };
    return Card(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: compact ? 12 : 15,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFE4F4EF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.elevator_rounded,
                color: Color(0xFF087F78),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lift.name,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(icon, size: 15, color: tint),
                      const SizedBox(width: 3),
                      Text(
                        label,
                        style: TextStyle(
                          color: tint,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (!compact) ...[
                        const SizedBox(width: 8),
                        Text(
                          '· ${lift.updated}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.blueGrey),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F5F3),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Text(
                    lift.floor == 0 ? 'G' : '${lift.floor}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF173542),
                    ),
                  ),
                  const Text(
                    'FLOOR',
                    style: TextStyle(
                      fontSize: 8,
                      letterSpacing: .5,
                      color: Colors.blueGrey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.subtitle,
    this.action,
  });
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: const Color(0xFF173542),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Colors.blueGrey),
            ),
          ],
        ),
      ),
      ?action,
    ],
  );
}

class _QueuePeek extends StatelessWidget {
  const _QueuePeek({required this.queues});
  final List<FloorQueue> queues;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: Column(
        children: queues
            .map(
              (queue) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  children: [
                    const Icon(
                      Icons.meeting_room_outlined,
                      color: Color(0xFF087F78),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        queue.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    _MiniCount(
                      label: 'UP',
                      count: queue.up,
                      tint: const Color(0xFF078B73),
                    ),
                    const SizedBox(width: 8),
                    _MiniCount(
                      label: 'DOWN',
                      count: queue.down,
                      tint: const Color(0xFF3C78A3),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    ),
  );
}

class _MiniCount extends StatelessWidget {
  const _MiniCount({
    required this.label,
    required this.count,
    required this.tint,
  });
  final String label;
  final int count;
  final Color tint;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
    decoration: BoxDecoration(
      color: tint.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Text(
      '$label  $count',
      style: TextStyle(color: tint, fontSize: 10, fontWeight: FontWeight.w900),
    ),
  );
}

class _SelectedFloorCard extends StatelessWidget {
  const _SelectedFloorCard({required this.queue});
  final FloorQueue queue;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.meeting_room_rounded, color: Color(0xFF087F78)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  queue.name,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                '${queue.total} waiting',
                style: const TextStyle(
                  color: Color(0xFF71828A),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _QueueDirection(
                  label: 'Going Up',
                  count: queue.up,
                  icon: Icons.north_rounded,
                  tint: const Color(0xFF078B73),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QueueDirection(
                  label: 'Going Down',
                  count: queue.down,
                  icon: Icons.south_rounded,
                  tint: const Color(0xFF3C78A3),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _QueueDirection extends StatelessWidget {
  const _QueueDirection({
    required this.label,
    required this.count,
    required this.icon,
    required this.tint,
  });
  final String label;
  final int count;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: tint.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: tint),
        const SizedBox(height: 10),
        Text(
          '$count',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(color: tint, fontWeight: FontWeight.w900),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: tint, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _FloorSummaryRow extends StatelessWidget {
  const _FloorSummaryRow({
    required this.queue,
    required this.selected,
    required this.onTap,
  });
  final FloorQueue queue;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    color: selected ? const Color(0xFFEBF7F3) : Colors.white,
    child: InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.layers_outlined,
                color: Color(0xFF087F78),
                size: 20,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                queue.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            Text(
              '↑ ${queue.up}',
              style: const TextStyle(
                color: Color(0xFF078B73),
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 11),
            Text(
              '↓ ${queue.down}',
              style: const TextStyle(
                color: Color(0xFF3C78A3),
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${queue.total}',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: const Color(0xFFE9F1F2),
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFF426772)),
        SizedBox(width: 9),
        Expanded(
          child: Text(
            'Preview data is for the dashboard layout only. It is not connected to a physical lift or Supabase yet.',
            style: TextStyle(
              color: Color(0xFF426772),
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ),
      ],
    ),
  );
}
