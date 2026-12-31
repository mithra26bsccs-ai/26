import 'package:flutter/material.dart';
import '../models/trip_models.dart';
import '../state/trip_store.dart';
import '../theme/app_theme.dart';

class TripDetailScreen extends StatefulWidget {
  final TripStore store;
  final String tripId;

  const TripDetailScreen({
    super.key,
    required this.store,
    required this.tripId,
  });

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final trip = widget.store.getById(widget.tripId);
        if (trip == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Trip not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(trip.title),
            actions: [
              IconButton(
                tooltip: 'Delete Trip',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  await widget.store.deleteTrip(trip.id);
                  navigator.pop();
                },
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: AppTheme.primaryTeal,
              indicatorColor: AppTheme.sunsetOrange,
              tabs: const [
                Tab(icon: Icon(Icons.place_rounded), text: 'Stops'),
                Tab(icon: Icon(Icons.calendar_today_rounded), text: 'Schedule'),
                Tab(icon: Icon(Icons.group_rounded), text: 'Pals'),
                Tab(icon: Icon(Icons.receipt_long_rounded), text: 'Split'),
                Tab(icon: Icon(Icons.checklist_rounded), text: 'Pack'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _StopsTab(trip: trip, store: widget.store),
              _ScheduleTab(trip: trip),
              _PalsTab(trip: trip, store: widget.store),
              _ExpensesTab(trip: trip, store: widget.store),
              _PackingTab(trip: trip, store: widget.store),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _handleFab(context, trip),
            child: const Icon(Icons.add_rounded),
          ),
        );
      },
    );
  }

  void _handleFab(BuildContext context, RoadTrip trip) {
    switch (_tabController.index) {
      case 0:
      case 1:
        _showAddStopSheet(context, trip);
        break;
      case 2:
        _showAddPalSheet(context, trip);
        break;
      case 3:
        _showAddExpenseSheet(context, trip);
        break;
      case 4:
        _showAddChecklistSheet(context, trip);
        break;
    }
  }

  Future<void> _showAddStopSheet(BuildContext context, RoadTrip trip) async {
    final titleCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: 'Day 1 • 2:00 PM');
    var selectedType = StopType.scenic;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Route Stop',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Stop Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: locCtrl,
                decoration: const InputDecoration(labelText: 'Location'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: timeCtrl,
                decoration: const InputDecoration(labelText: 'Time'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: StopType.values.map((t) {
                  return ChoiceChip(
                    label: Text(t.label),
                    selected: selectedType == t,
                    onSelected: (_) => setModalState(() => selectedType = t),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    widget.store.addStop(
                      trip.id,
                      TripStop(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: titleCtrl.text.trim(),
                        location: locCtrl.text.trim().isEmpty
                            ? 'Along the route'
                            : locCtrl.text.trim(),
                        type: selectedType,
                        timeLabel: timeCtrl.text.trim(),
                      ),
                    );
                    Navigator.of(ctx).pop();
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Add Stop'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddPalSheet(BuildContext context, RoadTrip trip) async {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController(text: 'Co-Pilot');
    const palette = [0xFF0F4C5C, 0xFFE36414, 0xFF2A9D8F, 0xFF8338EC, 0xFF9A031E];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Road Trip Pal',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Pal Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: roleCtrl,
              decoration: const InputDecoration(
                labelText: 'Crew Role (e.g. DJ, Navigator)',
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  final color = palette[trip.pals.length % palette.length];
                  widget.store.addPal(
                    trip.id,
                    TripPal(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: nameCtrl.text.trim(),
                      role: roleCtrl.text.trim().isEmpty
                          ? 'Passenger'
                          : roleCtrl.text.trim(),
                      colorValue: color,
                    ),
                  );
                  Navigator.of(ctx).pop();
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Add Pal'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddExpenseSheet(BuildContext context, RoadTrip trip) async {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    var paidBy = trip.pals.isNotEmpty ? trip.pals.first.id : 'me';
    var category = 'Fuel';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Log Trip Expense',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount (\$)',
                ),
              ),
              const SizedBox(height: 12),
              if (trip.pals.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: paidBy,
                  decoration: const InputDecoration(labelText: 'Paid By'),
                  items: trip.pals
                      .map(
                        (p) => DropdownMenuItem(
                          value: p.id,
                          child: Text(p.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => paidBy = v);
                  },
                ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ['Fuel', 'Food', 'Lodging', 'Tolls', 'Fun'].map((c) {
                  return ChoiceChip(
                    label: Text(c),
                    selected: category == c,
                    onSelected: (_) => setModalState(() => category = c),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final amount = double.tryParse(amountCtrl.text.trim());
                    if (titleCtrl.text.trim().isEmpty || amount == null) return;
                    widget.store.addExpense(
                      trip.id,
                      TripExpense(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: titleCtrl.text.trim(),
                        amount: amount,
                        paidByPalId: paidBy,
                        category: category,
                      ),
                    );
                    Navigator.of(ctx).pop();
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Save Expense'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddChecklistSheet(
    BuildContext context,
    RoadTrip trip,
  ) async {
    final titleCtrl = TextEditingController();
    var category = 'Gear';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Packing Item',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Item'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ['Car', 'Gear', 'Snacks', 'Docs'].map((c) {
                  return ChoiceChip(
                    label: Text(c),
                    selected: category == c,
                    onSelected: (_) => setModalState(() => category = c),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    widget.store.addChecklistItem(
                      trip.id,
                      ChecklistItem(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: titleCtrl.text.trim(),
                        category: category,
                      ),
                    );
                    Navigator.of(ctx).pop();
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Add Item'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StopsTab extends StatelessWidget {
  final RoadTrip trip;
  final TripStore store;
  const _StopsTab({required this.trip, required this.store});

  @override
  Widget build(BuildContext context) {
    if (trip.stops.isEmpty) {
      return const Center(
        child: Text('No stops yet. Tap + to add your first stop!'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: trip.stops.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final stop = trip.stops[index];
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              backgroundColor: stop.type.color.withValues(alpha: 0.14),
              child: Icon(stop.type.icon, color: stop.type.color),
            ),
            title: Text(
              stop.title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                decoration:
                    stop.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${stop.location} • ${stop.timeLabel}'),
                if (stop.notes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      stop.notes,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
            trailing: Checkbox(
              value: stop.isCompleted,
              onChanged: (_) => store.toggleStop(trip.id, stop.id),
            ),
          ),
        );
      },
    );
  }
}

class _ScheduleTab extends StatelessWidget {
  final RoadTrip trip;
  const _ScheduleTab({required this.trip});

  @override
  Widget build(BuildContext context) {
    if (trip.stops.isEmpty) {
      return const Center(
        child: Text('No scheduled activities yet. Tap + to add one!'),
      );
    }

    final Map<String, List<TripStop>> grouped = {};
    for (final stop in trip.stops) {
      final day = stop.timeLabel.contains('•')
          ? stop.timeLabel.split('•').first.trim()
          : 'Day 1';
      grouped.putIfAbsent(day, () => []).add(stop);
    }

    final days = grouped.keys.toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Card(
          color: AppTheme.primaryTeal.withValues(alpha: 0.08),
          child: ListTile(
            leading: const Icon(
              Icons.date_range_rounded,
              color: AppTheme.primaryTeal,
            ),
            title: Text(
              trip.dateRange,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: Text('${trip.routeLabel} • ${trip.distanceKm} km'),
          ),
        ),
        const SizedBox(height: 14),
        for (final day in days) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 4),
            child: Text(
              day,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryTeal,
              ),
            ),
          ),
          for (final item in grouped[day]!) ...[
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: item.type.color.withValues(alpha: 0.14),
                  child: Icon(item.type.icon, color: item.type.color),
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${item.timeLabel} • ${item.location}${item.notes.isNotEmpty ? '\n${item.notes}' : ''}',
                ),
                isThreeLine: item.notes.isNotEmpty,
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}

class _PalsTab extends StatelessWidget {
  final RoadTrip trip;
  final TripStore store;
  const _PalsTab({required this.trip, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: trip.pals.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final pal = trip.pals[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Color(pal.colorValue),
              child: Text(
                pal.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            title: Text(
              pal.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(pal.role),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Color(pal.colorValue).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                pal.role,
                style: TextStyle(
                  color: Color(pal.colorValue),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ExpensesTab extends StatelessWidget {
  final RoadTrip trip;
  final TripStore store;
  const _ExpensesTab({required this.trip, required this.store});

  @override
  Widget build(BuildContext context) {
    final palCount = trip.pals.isEmpty ? 1 : trip.pals.length;
    final perPal = trip.totalSpent / palCount;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Card(
          color: AppTheme.primaryTeal,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Trip Spend',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${trip.totalSpent.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Per Pal',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${perPal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: AppTheme.warmAmber,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (trip.expenses.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: Text('No expenses logged yet. Tap + to add one.'),
            ),
          )
        else
          for (final exp in trip.expenses) ...[
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.receipt_rounded),
                ),
                title: Text(
                  exp.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${exp.category} • Paid by ${_palName(exp.paidByPalId)}',
                ),
                trailing: Text(
                  '\$${exp.amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }

  String _palName(String id) {
    for (final p in trip.pals) {
      if (p.id == id) return p.name;
    }
    return 'Crew';
  }
}

class _PackingTab extends StatelessWidget {
  final RoadTrip trip;
  final TripStore store;
  const _PackingTab({required this.trip, required this.store});

  @override
  Widget build(BuildContext context) {
    final checked = trip.checklist.where((c) => c.isChecked).length;
    final total = trip.checklist.length;
    final ratio = total == 0 ? 0.0 : checked / total;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Packed $checked of $total items',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    color: AppTheme.sunsetOrange,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final item in trip.checklist) ...[
          Card(
            child: CheckboxListTile(
              value: item.isChecked,
              onChanged: (_) => store.toggleChecklistItem(trip.id, item.id),
              title: Text(
                item.title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  decoration:
                      item.isChecked ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text(item.category),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
