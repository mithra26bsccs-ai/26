import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/trip_models.dart';

class TripStore extends ChangeNotifier {
  static const String _storageKey = 'road_trip_pals_trips_v1';

  List<RoadTrip> _trips = [];
  bool _isLoaded = false;

  List<RoadTrip> get trips => List.unmodifiable(_trips);
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _trips = decoded
            .map((e) => RoadTrip.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _trips = _seedTrips();
      }
    } else {
      _trips = _seedTrips();
      await _persist();
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_trips.map((t) => t.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  RoadTrip? getById(String id) {
    for (final trip in _trips) {
      if (trip.id == id) return trip;
    }
    return null;
  }

  Future<void> addTrip(RoadTrip trip) async {
    _trips.insert(0, trip);
    notifyListeners();
    await _persist();
  }

  Future<void> deleteTrip(String tripId) async {
    _trips.removeWhere((t) => t.id == tripId);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleStop(String tripId, String stopId) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index == -1) return;
    final trip = _trips[index];
    final updatedStops = trip.stops
        .map((s) => s.id == stopId ? s.copyWith(isCompleted: !s.isCompleted) : s)
        .toList();
    _trips[index] = trip.copyWith(stops: updatedStops);
    notifyListeners();
    await _persist();
  }

  Future<void> addStop(String tripId, TripStop stop) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index == -1) return;
    final trip = _trips[index];
    _trips[index] = trip.copyWith(stops: [...trip.stops, stop]);
    notifyListeners();
    await _persist();
  }

  Future<void> addPal(String tripId, TripPal pal) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index == -1) return;
    final trip = _trips[index];
    _trips[index] = trip.copyWith(pals: [...trip.pals, pal]);
    notifyListeners();
    await _persist();
  }

  Future<void> addExpense(String tripId, TripExpense expense) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index == -1) return;
    final trip = _trips[index];
    _trips[index] = trip.copyWith(expenses: [expense, ...trip.expenses]);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleChecklistItem(String tripId, String itemId) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index == -1) return;
    final trip = _trips[index];
    final updated = trip.checklist
        .map((c) => c.id == itemId ? c.copyWith(isChecked: !c.isChecked) : c)
        .toList();
    _trips[index] = trip.copyWith(checklist: updated);
    notifyListeners();
    await _persist();
  }

  Future<void> addChecklistItem(String tripId, ChecklistItem item) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index == -1) return;
    final trip = _trips[index];
    _trips[index] = trip.copyWith(checklist: [...trip.checklist, item]);
    notifyListeners();
    await _persist();
  }

  static List<RoadTrip> _seedTrips() {
    return [
      RoadTrip(
        id: 'pch-2026',
        title: 'Pacific Coast Highway',
        routeLabel: 'San Francisco → Big Sur → Santa Barbara',
        dateRange: 'May 14 – May 18',
        distanceKm: 560,
        accentColorValue: 0xFF0F4C5C,
        pals: const [
          TripPal(
            id: 'p1',
            name: 'Maya Lin',
            role: 'Driver',
            colorValue: 0xFF0F4C5C,
          ),
          TripPal(
            id: 'p2',
            name: 'Leo Vance',
            role: 'Navigator',
            colorValue: 0xFFE36414,
          ),
          TripPal(
            id: 'p3',
            name: 'Samira Patel',
            role: 'DJ & Snacks',
            colorValue: 0xFF2A9D8F,
          ),
        ],
        stops: const [
          TripStop(
            id: 's1',
            title: 'Bixby Creek Bridge',
            location: 'Big Sur, CA',
            type: StopType.scenic,
            timeLabel: 'Day 1 • 10:30 AM',
            notes: 'Quick photo stop at the north turnout.',
            isCompleted: true,
          ),
          TripStop(
            id: 's2',
            title: 'Nepenthe Cliffside Lunch',
            location: 'Highway 1, Big Sur',
            type: StopType.food,
            timeLabel: 'Day 1 • 1:00 PM',
            notes: 'Ambrosia burger & ocean terrace view.',
            isCompleted: true,
          ),
          TripStop(
            id: 's3',
            title: 'McWay Falls Overlook',
            location: 'Julia Pfeiffer Burns State Park',
            type: StopType.activity,
            timeLabel: 'Day 1 • 3:30 PM',
            notes: 'Short 0.5-mile trail to the cove.',
          ),
          TripStop(
            id: 's4',
            title: 'Cambria Pines Lodge',
            location: 'Cambria, CA',
            type: StopType.stay,
            timeLabel: 'Day 1 • 6:30 PM',
            notes: 'Check-in & campfire.',
          ),
        ],
        expenses: const [
          TripExpense(
            id: 'e1',
            title: 'Full Tank – Chevron',
            amount: 64.50,
            paidByPalId: 'p1',
            category: 'Fuel',
          ),
          TripExpense(
            id: 'e2',
            title: 'Cliffside Lunch',
            amount: 92.00,
            paidByPalId: 'p2',
            category: 'Food',
          ),
          TripExpense(
            id: 'e3',
            title: 'Road Snacks & Cold Brew',
            amount: 28.40,
            paidByPalId: 'p3',
            category: 'Food',
          ),
        ],
        checklist: const [
          ChecklistItem(
            id: 'c1',
            title: 'Offline Google Maps downloaded',
            category: 'Car',
            isChecked: true,
          ),
          ChecklistItem(
            id: 'c2',
            title: 'USB-C car charger & aux cable',
            category: 'Gear',
            isChecked: true,
          ),
          ChecklistItem(
            id: 'c3',
            title: 'Cooler with sparkling water',
            category: 'Snacks',
          ),
          ChecklistItem(
            id: 'c4',
            title: 'National Parks pass',
            category: 'Docs',
          ),
        ],
      ),
      RoadTrip(
        id: 'blue-ridge-2026',
        title: 'Blue Ridge Parkway',
        routeLabel: 'Shenandoah → Asheville → Great Smoky Mtns',
        dateRange: 'Oct 9 – Oct 12',
        distanceKm: 755,
        accentColorValue: 0xFFE36414,
        pals: const [
          TripPal(
            id: 'p4',
            name: 'Maya Lin',
            role: 'Driver',
            colorValue: 0xFF0F4C5C,
          ),
          TripPal(
            id: 'p5',
            name: 'Noah Brooks',
            role: 'Photographer',
            colorValue: 0xFF8338EC,
          ),
        ],
        stops: const [
          TripStop(
            id: 's5',
            title: 'Mabry Mill',
            location: 'Meadows of Dan, VA',
            type: StopType.scenic,
            timeLabel: 'Day 1 • 11:00 AM',
            notes: 'Historic gristmill & autumn foliage.',
          ),
          TripStop(
            id: 's6',
            title: 'Craggy Gardens',
            location: 'Blue Ridge Pkwy Mile 364',
            type: StopType.activity,
            timeLabel: 'Day 2 • 4:30 PM',
            notes: 'Sunset hike above the clouds.',
          ),
        ],
        expenses: const [
          TripExpense(
            id: 'e4',
            title: 'Cabin Deposit',
            amount: 180.00,
            paidByPalId: 'p4',
            category: 'Lodging',
          ),
        ],
        checklist: const [
          ChecklistItem(
            id: 'c5',
            title: 'Fleece jackets & rain shells',
            category: 'Gear',
          ),
          ChecklistItem(
            id: 'c6',
            title: 'Camera + extra SD card',
            category: 'Gear',
            isChecked: true,
          ),
        ],
      ),
    ];
  }
}
