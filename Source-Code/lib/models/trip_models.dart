import 'package:flutter/material.dart';

enum StopType { scenic, food, fuel, stay, activity }

extension StopTypeX on StopType {
  String get label {
    switch (this) {
      case StopType.scenic:
        return 'Scenic';
      case StopType.food:
        return 'Food';
      case StopType.fuel:
        return 'Fuel';
      case StopType.stay:
        return 'Stay';
      case StopType.activity:
        return 'Activity';
    }
  }

  IconData get icon {
    switch (this) {
      case StopType.scenic:
        return Icons.landscape_rounded;
      case StopType.food:
        return Icons.restaurant_rounded;
      case StopType.fuel:
        return Icons.local_gas_station_rounded;
      case StopType.stay:
        return Icons.hotel_rounded;
      case StopType.activity:
        return Icons.hiking_rounded;
    }
  }

  Color get color {
    switch (this) {
      case StopType.scenic:
        return const Color(0xFF2A9D8F);
      case StopType.food:
        return const Color(0xFFE76F51);
      case StopType.fuel:
        return const Color(0xFFE9C46A);
      case StopType.stay:
        return const Color(0xFF457B9D);
      case StopType.activity:
        return const Color(0xFF8338EC);
    }
  }
}

class TripPal {
  final String id;
  final String name;
  final String role;
  final int colorValue;

  const TripPal({
    required this.id,
    required this.name,
    required this.role,
    required this.colorValue,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'colorValue': colorValue,
      };

  factory TripPal.fromJson(Map<String, dynamic> json) => TripPal(
        id: json['id'] as String,
        name: json['name'] as String,
        role: json['role'] as String,
        colorValue: json['colorValue'] as int,
      );
}

class TripStop {
  final String id;
  final String title;
  final String location;
  final StopType type;
  final String timeLabel;
  final String notes;
  final bool isCompleted;

  const TripStop({
    required this.id,
    required this.title,
    required this.location,
    required this.type,
    required this.timeLabel,
    this.notes = '',
    this.isCompleted = false,
  });

  TripStop copyWith({bool? isCompleted}) => TripStop(
        id: id,
        title: title,
        location: location,
        type: type,
        timeLabel: timeLabel,
        notes: notes,
        isCompleted: isCompleted ?? this.isCompleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'location': location,
        'type': type.name,
        'timeLabel': timeLabel,
        'notes': notes,
        'isCompleted': isCompleted,
      };

  factory TripStop.fromJson(Map<String, dynamic> json) => TripStop(
        id: json['id'] as String,
        title: json['title'] as String,
        location: json['location'] as String,
        type: StopType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => StopType.scenic,
        ),
        timeLabel: json['timeLabel'] as String,
        notes: (json['notes'] as String?) ?? '',
        isCompleted: (json['isCompleted'] as bool?) ?? false,
      );
}

class TripExpense {
  final String id;
  final String title;
  final double amount;
  final String paidByPalId;
  final String category;

  const TripExpense({
    required this.id,
    required this.title,
    required this.amount,
    required this.paidByPalId,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'paidByPalId': paidByPalId,
        'category': category,
      };

  factory TripExpense.fromJson(Map<String, dynamic> json) => TripExpense(
        id: json['id'] as String,
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        paidByPalId: json['paidByPalId'] as String,
        category: json['category'] as String,
      );
}

class ChecklistItem {
  final String id;
  final String title;
  final String category;
  final bool isChecked;

  const ChecklistItem({
    required this.id,
    required this.title,
    required this.category,
    this.isChecked = false,
  });

  ChecklistItem copyWith({bool? isChecked}) => ChecklistItem(
        id: id,
        title: title,
        category: category,
        isChecked: isChecked ?? this.isChecked,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'isChecked': isChecked,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        isChecked: (json['isChecked'] as bool?) ?? false,
      );
}

class RoadTrip {
  final String id;
  final String title;
  final String routeLabel;
  final String dateRange;
  final int distanceKm;
  final int accentColorValue;
  final List<TripPal> pals;
  final List<TripStop> stops;
  final List<TripExpense> expenses;
  final List<ChecklistItem> checklist;

  const RoadTrip({
    required this.id,
    required this.title,
    required this.routeLabel,
    required this.dateRange,
    required this.distanceKm,
    required this.accentColorValue,
    required this.pals,
    required this.stops,
    required this.expenses,
    required this.checklist,
  });

  double get totalSpent =>
      expenses.fold(0.0, (sum, item) => sum + item.amount);

  int get completedStops => stops.where((s) => s.isCompleted).length;

  double get progress =>
      stops.isEmpty ? 0.0 : completedStops / stops.length;

  RoadTrip copyWith({
    List<TripPal>? pals,
    List<TripStop>? stops,
    List<TripExpense>? expenses,
    List<ChecklistItem>? checklist,
  }) =>
      RoadTrip(
        id: id,
        title: title,
        routeLabel: routeLabel,
        dateRange: dateRange,
        distanceKm: distanceKm,
        accentColorValue: accentColorValue,
        pals: pals ?? this.pals,
        stops: stops ?? this.stops,
        expenses: expenses ?? this.expenses,
        checklist: checklist ?? this.checklist,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'routeLabel': routeLabel,
        'dateRange': dateRange,
        'distanceKm': distanceKm,
        'accentColorValue': accentColorValue,
        'pals': pals.map((e) => e.toJson()).toList(),
        'stops': stops.map((e) => e.toJson()).toList(),
        'expenses': expenses.map((e) => e.toJson()).toList(),
        'checklist': checklist.map((e) => e.toJson()).toList(),
      };

  factory RoadTrip.fromJson(Map<String, dynamic> json) => RoadTrip(
        id: json['id'] as String,
        title: json['title'] as String,
        routeLabel: json['routeLabel'] as String,
        dateRange: json['dateRange'] as String,
        distanceKm: json['distanceKm'] as int,
        accentColorValue: json['accentColorValue'] as int,
        pals: (json['pals'] as List)
            .map((e) => TripPal.fromJson(e as Map<String, dynamic>))
            .toList(),
        stops: (json['stops'] as List)
            .map((e) => TripStop.fromJson(e as Map<String, dynamic>))
            .toList(),
        expenses: (json['expenses'] as List)
            .map((e) => TripExpense.fromJson(e as Map<String, dynamic>))
            .toList(),
        checklist: (json['checklist'] as List)
            .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
