import 'package:flutter/material.dart';
import '../models/trip_models.dart';
import '../state/trip_store.dart';
import '../theme/app_theme.dart';
import 'trip_detail_screen.dart';

class TripPlannerScreen extends StatefulWidget {
  final TripStore store;

  const TripPlannerScreen({super.key, required this.store});

  @override
  State<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends State<TripPlannerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _originCtrl = TextEditingController();
  final _destinationCtrl = TextEditingController();
  final _distanceCtrl = TextEditingController(text: '350');
  final _waypointCtrl = TextEditingController();

  DateTimeRange? _dateRange;
  final List<String> _waypoints = [];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _originCtrl.dispose();
    _destinationCtrl.dispose();
    _distanceCtrl.dispose();
    _waypointCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 730)),
      initialDateRange: _dateRange ??
          DateTimeRange(
            start: now.add(const Duration(days: 7)),
            end: now.add(const Duration(days: 10)),
          ),
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}';
  }

  String get _dateLabel {
    if (_dateRange == null) return 'Select travel dates';
    final days = _dateRange!.duration.inDays + 1;
    return '${_formatDate(_dateRange!.start)} – ${_formatDate(_dateRange!.end)} ($days days)';
  }

  void _addWaypoint() {
    final wp = _waypointCtrl.text.trim();
    if (wp.isEmpty) return;
    setState(() {
      _waypoints.add(wp);
      _waypointCtrl.clear();
    });
  }

  Future<void> _createTrip() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final origin = _originCtrl.text.trim();
    final dest = _destinationCtrl.text.trim();
    final routeParts = [origin, ..._waypoints, dest]
        .where((e) => e.isNotEmpty)
        .toList();
    final routeLabel = routeParts.join(' → ');

    final stops = <TripStop>[
      for (var i = 0; i < _waypoints.length; i++)
        TripStop(
          id: 'wp-${DateTime.now().millisecondsSinceEpoch}-$i',
          title: _waypoints[i],
          location: _waypoints[i],
          type: StopType.scenic,
          timeLabel: 'Day ${i + 1}',
        ),
      if (dest.isNotEmpty)
        TripStop(
          id: 'dest-${DateTime.now().millisecondsSinceEpoch}',
          title: dest,
          location: dest,
          type: StopType.stay,
          timeLabel: 'Arrival',
        ),
    ];

    final newTrip = RoadTrip(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleCtrl.text.trim(),
      routeLabel: routeLabel.isEmpty ? dest : routeLabel,
      dateRange: _dateRange == null
          ? 'Flexible Dates'
          : '${_formatDate(_dateRange!.start)} – ${_formatDate(_dateRange!.end)}',
      distanceKm: int.tryParse(_distanceCtrl.text.trim()) ?? 300,
      accentColorValue: AppTheme.primaryTeal.toARGB32(),
      pals: const [
        TripPal(
          id: 'me',
          name: 'You',
          role: 'Driver',
          colorValue: 0xFF0F4C5C,
        ),
      ],
      stops: stops,
      expenses: const [],
      checklist: const [
        ChecklistItem(
          id: 'cl-1',
          title: 'Download offline maps',
          category: 'Car',
        ),
      ],
    );

    await widget.store.addTrip(newTrip);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => TripDetailScreen(
          store: widget.store,
          tripId: newTrip.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan a Road Trip'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Trip Name',
                  hintText: 'e.g. Autumn Mountain Escape',
                  prefixIcon: Icon(Icons.edit_road_rounded),
                ),
                validator: (v) => (v?.trim().isEmpty ?? true)
                    ? 'Please enter a trip name'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _originCtrl,
                decoration: const InputDecoration(
                  labelText: 'Starting Point',
                  hintText: 'e.g. Denver, CO',
                  prefixIcon: Icon(Icons.trip_origin_rounded),
                ),
                validator: (v) => (v?.trim().isEmpty ?? true)
                    ? 'Please enter a starting point'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _destinationCtrl,
                decoration: const InputDecoration(
                  labelText: 'Final Destination',
                  hintText: 'e.g. Moab, UT',
                  prefixIcon: Icon(Icons.flag_rounded),
                ),
                validator: (v) => (v?.trim().isEmpty ?? true)
                    ? 'Please enter a destination'
                    : null,
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDateRange,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Travel Dates',
                    prefixIcon: Icon(Icons.date_range_rounded),
                    suffixIcon: Icon(Icons.chevron_right_rounded),
                  ),
                  child: Text(
                    _dateLabel,
                    style: TextStyle(
                      fontSize: 15,
                      color: _dateRange == null ? Colors.black54 : null,
                      fontWeight:
                          _dateRange == null ? FontWeight.w400 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _distanceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Estimated Distance (km)',
                  prefixIcon: Icon(Icons.route_rounded),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Stops Along the Way (Optional)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _waypointCtrl,
                      onSubmitted: (_) => _addWaypoint(),
                      decoration: const InputDecoration(
                        hintText: 'Add a stopover city or park',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.tonal(
                    onPressed: _addWaypoint,
                    child: const Text('Add'),
                  ),
                ],
              ),
              if (_waypoints.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < _waypoints.length; i++)
                      Chip(
                        label: Text(_waypoints[i]),
                        onDeleted: () =>
                            setState(() => _waypoints.removeAt(i)),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _createTrip,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryTeal,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text(
                  'Create & Open Trip',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
