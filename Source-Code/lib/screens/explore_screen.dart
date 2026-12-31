import 'package:flutter/material.dart';
import '../models/trip_models.dart';
import '../state/trip_store.dart';

class ExploreScreen extends StatelessWidget {
  final TripStore store;
  final VoidCallback onTripCloned;

  const ExploreScreen({
    super.key,
    required this.store,
    required this.onTripCloned,
  });

  static final List<_RouteIdea> _ideas = [
    const _RouteIdea(
      title: 'Ring Road Iceland',
      route: 'Reykjavik → Vik → Akureyri',
      distanceKm: 1320,
      days: '7 Days',
      tag: 'Epic Waterfalls',
      colorValue: 0xFF1D3557,
      stops: [
        TripStop(
          id: 'ex-1',
          title: 'Skógafoss Waterfall',
          location: 'South Coast',
          type: StopType.scenic,
          timeLabel: 'Day 1 • 11:00 AM',
        ),
        TripStop(
          id: 'ex-2',
          title: 'Jökulsárlón Glacier Lagoon',
          location: 'Southeast Iceland',
          type: StopType.activity,
          timeLabel: 'Day 2 • 2:00 PM',
        ),
      ],
    ),
    const _RouteIdea(
      title: 'Route 66 Classic',
      route: 'Flagstaff → Seligman → Santa Monica',
      distanceKm: 780,
      days: '4 Days',
      tag: 'Retro Diners',
      colorValue: 0xFFE36414,
      stops: [
        TripStop(
          id: 'ex-3',
          title: 'Delgadillo’s Snow Cap',
          location: 'Seligman, AZ',
          type: StopType.food,
          timeLabel: 'Day 1 • 12:30 PM',
        ),
        TripStop(
          id: 'ex-4',
          title: 'Santa Monica Pier',
          location: 'End of the Trail',
          type: StopType.scenic,
          timeLabel: 'Day 4 • 5:00 PM',
        ),
      ],
    ),
    const _RouteIdea(
      title: 'Great Ocean Road',
      route: 'Torquay → Twelve Apostles → Port Fairy',
      distanceKm: 243,
      days: '2 Days',
      tag: 'Coastal Cliffs',
      colorValue: 0xFF2A9D8F,
      stops: [
        TripStop(
          id: 'ex-5',
          title: 'Twelve Apostles Lookout',
          location: 'Port Campbell',
          type: StopType.scenic,
          timeLabel: 'Day 1 • 4:30 PM',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            const Text(
              'Explore Routes',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Curated road trip blueprints you can clone in one tap.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 18),
            for (final idea in _ideas) ...[
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      color: Color(idea.colorValue),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    idea.tag,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  idea.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  idea.route,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                idea.days,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${idea.distanceKm} km',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Text(
                            '${idea.stops.length} featured stops included',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                          const Spacer(),
                          FilledButton.tonalIcon(
                            onPressed: () {
                              final cloned = RoadTrip(
                                id: DateTime.now()
                                    .millisecondsSinceEpoch
                                    .toString(),
                                title: idea.title,
                                routeLabel: idea.route,
                                dateRange: idea.days,
                                distanceKm: idea.distanceKm,
                                accentColorValue: idea.colorValue,
                                pals: const [
                                  TripPal(
                                    id: 'me',
                                    name: 'You',
                                    role: 'Driver',
                                    colorValue: 0xFF0F4C5C,
                                  ),
                                ],
                                stops: idea.stops,
                                expenses: const [],
                                checklist: const [
                                  ChecklistItem(
                                    id: 'cl-1',
                                    title: 'Check tire pressure & spare',
                                    category: 'Car',
                                  ),
                                ],
                              );
                              store.addTrip(cloned);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Added "${idea.title}" to My Trips!',
                                  ),
                                ),
                              );
                              onTripCloned();
                            },
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            label: const Text('Clone Trip'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }
}

class _RouteIdea {
  final String title;
  final String route;
  final int distanceKm;
  final String days;
  final String tag;
  final int colorValue;
  final List<TripStop> stops;

  const _RouteIdea({
    required this.title,
    required this.route,
    required this.distanceKm,
    required this.days,
    required this.tag,
    required this.colorValue,
    required this.stops,
  });
}
