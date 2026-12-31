import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BudgetPlannerScreen extends StatefulWidget {
  const BudgetPlannerScreen({super.key});

  @override
  State<BudgetPlannerScreen> createState() => _BudgetPlannerScreenState();
}

class _BudgetPlannerScreenState extends State<BudgetPlannerScreen> {
  int _days = 3;
  int _pals = 3;
  double _distanceKm = 450;
  double _lodgingPerNight = 140;
  double _foodPerDayPerPal = 45;
  double _activitiesTotal = 120;

  double get _fuelCost => (_distanceKm / 100) * 14.5;
  double get _lodgingCost => _lodgingPerNight * (_days > 1 ? _days - 1 : 0);
  double get _foodCost => _foodPerDayPerPal * _days * _pals;
  double get _totalCost =>
      _fuelCost + _lodgingCost + _foodCost + _activitiesTotal;
  double get _perPalCost => _totalCost / _pals;

  @override
  Widget build(BuildContext context) {
    final items = [
      _BudgetItem(
        label: 'Fuel & Charging',
        amount: _fuelCost,
        icon: Icons.local_gas_station_rounded,
        color: const Color(0xFFE9C46A),
      ),
      _BudgetItem(
        label: 'Lodging (${_days > 1 ? _days - 1 : 0} nights)',
        amount: _lodgingCost,
        icon: Icons.hotel_rounded,
        color: const Color(0xFF457B9D),
      ),
      _BudgetItem(
        label: 'Food & Snacks',
        amount: _foodCost,
        icon: Icons.restaurant_rounded,
        color: AppTheme.sunsetOrange,
      ),
      _BudgetItem(
        label: 'Activities & Tolls',
        amount: _activitiesTotal,
        icon: Icons.local_activity_rounded,
        color: const Color(0xFF2A9D8F),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Budget Planner')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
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
                          'Estimated Total',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${_totalCost.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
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
                        '\$${_perPalCost.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: AppTheme.warmAmber,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Trip Parameters',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _SliderRow(
                    label: 'Trip Duration',
                    valueLabel: '$_days days',
                    value: _days.toDouble(),
                    min: 1,
                    max: 14,
                    divisions: 13,
                    onChanged: (v) => setState(() => _days = v.round()),
                  ),
                  _SliderRow(
                    label: 'Number of Pals',
                    valueLabel: '$_pals pals',
                    value: _pals.toDouble(),
                    min: 1,
                    max: 8,
                    divisions: 7,
                    onChanged: (v) => setState(() => _pals = v.round()),
                  ),
                  _SliderRow(
                    label: 'Estimated Distance',
                    valueLabel: '${_distanceKm.round()} km',
                    value: _distanceKm,
                    min: 50,
                    max: 2000,
                    divisions: 39,
                    onChanged: (v) => setState(() => _distanceKm = v),
                  ),
                  _SliderRow(
                    label: 'Lodging / Night',
                    valueLabel: '\$${_lodgingPerNight.round()}',
                    value: _lodgingPerNight,
                    min: 0,
                    max: 400,
                    divisions: 40,
                    onChanged: (v) => setState(() => _lodgingPerNight = v),
                  ),
                  _SliderRow(
                    label: 'Food / Day / Pal',
                    valueLabel: '\$${_foodPerDayPerPal.round()}',
                    value: _foodPerDayPerPal,
                    min: 10,
                    max: 150,
                    divisions: 28,
                    onChanged: (v) => setState(() => _foodPerDayPerPal = v),
                  ),
                  _SliderRow(
                    label: 'Activities & Tolls',
                    valueLabel: '\$${_activitiesTotal.round()}',
                    value: _activitiesTotal,
                    min: 0,
                    max: 500,
                    divisions: 50,
                    onChanged: (v) => setState(() => _activitiesTotal = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Estimated Expenses Breakdown',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final item in items) ...[
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: item.color.withValues(alpha: 0.16),
                  child: Icon(item.icon, color: item.color),
                ),
                title: Text(
                  item.label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: Text(
                  '\$${item.amount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(
              valueLabel,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryTeal,
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _BudgetItem {
  final String label;
  final double amount;
  final IconData icon;
  final Color color;

  const _BudgetItem({
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
  });
}
