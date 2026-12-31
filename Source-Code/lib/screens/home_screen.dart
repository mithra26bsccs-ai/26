import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/trip_models.dart';
import '../state/trip_store.dart';
import '../theme/app_theme.dart';
import 'budget_planner_screen.dart';
import 'destination_detail_screen.dart';
import 'notifications_screen.dart';
import 'trip_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final TripStore store;
  final VoidCallback onOpenTrips;

  const HomeScreen({
    super.key,
    required this.store,
    required this.onOpenTrips,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _favKey = 'favourite_destinations_v1';
  String _selectedOption = 'All';
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();
  Set<String> _favourites = {};

  @override
  void initState() {
    super.initState();
    _loadFavourites();
  }

  Future<void> _loadFavourites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_favKey) ?? [];
    if (!mounted) return;
    setState(() => _favourites = list.toSet());
  }

  Future<void> _toggleFavourite(String name) async {
    setState(() {
      if (_favourites.contains(name)) {
        _favourites.remove(name);
      } else {
        _favourites.add(name);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favKey, _favourites.toList());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  static const List<_TravelOption> _travelOptions = [
    _TravelOption(
      label: 'All',
      icon: Icons.public_rounded,
      color: AppTheme.primaryTeal,
    ),
    _TravelOption(
      label: 'Scenic Drives',
      icon: Icons.landscape_rounded,
      color: Color(0xFF2A9D8F),
    ),
    _TravelOption(
      label: 'Coastal',
      icon: Icons.waves_rounded,
      color: Color(0xFF0077B6),
    ),
    _TravelOption(
      label: 'Mountains',
      icon: Icons.terrain_rounded,
      color: Color(0xFF8338EC),
    ),
    _TravelOption(
      label: 'Foodie',
      icon: Icons.restaurant_rounded,
      color: AppTheme.sunsetOrange,
    ),
  ];

  static const List<_PopularDestination> _destinations = [
    _PopularDestination(
      name: 'Big Sur Coastline',
      region: 'California, USA',
      category: 'Coastal',
      distanceKm: 240,
      duration: '2–3 Days',
      rating: '4.9',
      highlight: 'Cliffside ocean views, Bixby Bridge & redwood groves',
      colors: [Color(0xFF0F4C5C), Color(0xFF2A9D8F)],
      icon: Icons.waves_rounded,
    ),
    _PopularDestination(
      name: 'Banff & Icefields Pkwy',
      region: 'Alberta, Canada',
      category: 'Mountains',
      distanceKm: 290,
      duration: '3–4 Days',
      rating: '4.9',
      highlight: 'Turquoise glacial lakes, alpine peaks & wildlife',
      colors: [Color(0xFF1D3557), Color(0xFF457B9D)],
      icon: Icons.terrain_rounded,
    ),
    _PopularDestination(
      name: 'Amalfi Coast Drive',
      region: 'Campania, Italy',
      category: 'Scenic Drives',
      distanceKm: 110,
      duration: '2 Days',
      rating: '4.8',
      highlight: 'Pastel cliffside villages, lemon groves & espresso stops',
      colors: [Color(0xFFE36414), Color(0xFFFB8B24)],
      icon: Icons.directions_car_filled_rounded,
    ),
    _PopularDestination(
      name: 'Austin to Hill Country',
      region: 'Texas, USA',
      category: 'Foodie',
      distanceKm: 185,
      duration: 'Weekend',
      rating: '4.7',
      highlight: 'Smokehouse BBQ, wildflower trails & live music',
      colors: [Color(0xFF9A031E), Color(0xFFE36414)],
      icon: Icons.restaurant_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = _destinations.where((d) {
      final matchesCategory =
          _selectedOption == 'All' || d.category == _selectedOption;
      final matchesQuery = q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.region.toLowerCase().contains(q) ||
          d.category.toLowerCase().contains(q) ||
          d.highlight.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _TravelHeroHeader(onOpenTrips: widget.onOpenTrips),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Search destinations, regions, or vibes...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Travel Options',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _selectedOption = 'All'),
                    child: const Text('View All'),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: _travelOptions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final opt = _travelOptions[index];
                  final selected = _selectedOption == opt.label;
                  return FilterChip(
                    selected: selected,
                    showCheckmark: false,
                    avatar: Icon(
                      opt.icon,
                      size: 18,
                      color: selected ? Colors.white : opt.color,
                    ),
                    label: Text(
                      opt.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : null,
                      ),
                    ),
                    selectedColor: opt.color,
                    onSelected: (_) =>
                        setState(() => _selectedOption = opt.label),
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 22, 20, 12),
              child: Text(
                'Favourite Places',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ),
          if (_favourites.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Text(
                  'Tap the heart icon on any destination to save it here.',
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: SizedBox(
                height: 112,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: _destinations
                      .where((d) => _favourites.contains(d.name))
                      .length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final fav = _destinations
                        .where((d) => _favourites.contains(d.name))
                        .toList()[index];
                    return Container(
                      width: 185,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: fav.colors),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(fav.icon, color: Colors.white, size: 22),
                              GestureDetector(
                                onTap: () => _toggleFavourite(fav.name),
                                child: const Icon(
                                  Icons.favorite_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fav.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                fav.region,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 22, 20, 12),
              child: Text(
                'Popular Destinations',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ),
          if (filtered.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 36),
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded, size: 48, color: Colors.black38),
                    SizedBox(height: 10),
                    Text(
                      'No matching destinations found',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Try another keyword or clear your filter.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              sliver: SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final dest = filtered[index];
                  return _DestinationCard(
                    destination: dest,
                    isFavourite: _favourites.contains(dest.name),
                    onToggleFavourite: () => _toggleFavourite(dest.name),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DestinationDetailScreen(
                            destination: DestinationDetailData(
                              name: dest.name,
                              region: dest.region,
                              category: dest.category,
                              distanceKm: dest.distanceKm,
                              duration: dest.duration,
                              rating: dest.rating,
                              description: dest.highlight,
                              colors: dest.colors,
                              icon: dest.icon,
                              attractions: [
                                '${dest.name} Overlook',
                                '${dest.region} Scenic Trail',
                                'Local Roadside Diner',
                              ],
                              bestTimeToVisit: 'Spring & Autumn (Mild weather)',
                              roadTips:
                                  'Fuel up before remote stretches; download offline maps.',
                              permitInfo:
                                  'Check local park day-pass requirements.',
                            ),
                            onStartTrip: () {
                              Navigator.of(context).pop();
                              _startTripFromDestination(context, dest);
                            },
                          ),
                        ),
                      );
                    },
                    onStartTrip: () => _startTripFromDestination(context, dest),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _startTripFromDestination(
    BuildContext context,
    _PopularDestination dest,
  ) async {
    final newTrip = RoadTrip(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: dest.name,
      routeLabel: dest.region,
      dateRange: dest.duration,
      distanceKm: dest.distanceKm,
      accentColorValue: dest.colors.first.toARGB32(),
      pals: const [
        TripPal(
          id: 'me',
          name: 'You',
          role: 'Driver',
          colorValue: 0xFF0F4C5C,
        ),
      ],
      stops: [
        TripStop(
          id: 'stop-1',
          title: '${dest.name} Viewpoint',
          location: dest.region,
          type: StopType.scenic,
          timeLabel: 'Day 1 • 10:00 AM',
          notes: dest.highlight,
        ),
      ],
      expenses: const [],
      checklist: const [
        ChecklistItem(
          id: 'pack-1',
          title: 'Download offline maps',
          category: 'Car',
        ),
      ],
    );
    await widget.store.addTrip(newTrip);
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TripDetailScreen(
          store: widget.store,
          tripId: newTrip.id,
        ),
      ),
    );
  }
}

class _TravelHeroHeader extends StatelessWidget {
  final VoidCallback onOpenTrips;

  const _TravelHeroHeader({required this.onOpenTrips});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF092C36),
            AppTheme.primaryTeal,
            Color(0xFF1F6A78),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: CustomPaint(
          painter: _TravelBackdropPainter(),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.explore_rounded,
                              color: AppTheme.warmAmber,
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Road Trip Pals',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const NotificationsScreen(),
                            ),
                          );
                        },
                        tooltip: 'Notifications',
                        icon: const Icon(
                          Icons.notifications_outlined,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const BudgetPlannerScreen(),
                            ),
                          );
                        },
                        tooltip: 'Budget Planner',
                        icon: const Icon(
                          Icons.calculate_rounded,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        onPressed: onOpenTrips,
                        tooltip: 'My Trips',
                        icon: const Icon(
                          Icons.luggage_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Where is your\nnext road trip?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pick a scenic route, rally your crew, and hit the highway.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TravelBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sunPaint = Paint()
      ..color = AppTheme.warmAmber.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.22),
      size.width * 0.16,
      sunPaint,
    );

    final ridgePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;
    final ridgePath = Path()
      ..moveTo(0, size.height * 0.82)
      ..lineTo(size.width * 0.25, size.height * 0.56)
      ..lineTo(size.width * 0.52, size.height * 0.78)
      ..lineTo(size.width * 0.78, size.height * 0.50)
      ..lineTo(size.width, size.height * 0.75)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(ridgePath, ridgePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DestinationCard extends StatelessWidget {
  final _PopularDestination destination;
  final bool isFavourite;
  final VoidCallback onToggleFavourite;
  final VoidCallback onTap;
  final VoidCallback onStartTrip;

  const _DestinationCard({
    required this.destination,
    required this.isFavourite,
    required this.onToggleFavourite,
    required this.onTap,
    required this.onStartTrip,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: destination.colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white.withValues(alpha: 0.20),
                  child: Icon(
                    destination.icon,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        destination.region,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppTheme.warmAmber,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        destination.rating,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onToggleFavourite,
                  icon: Icon(
                    isFavourite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  destination.highlight,
                  style: const TextStyle(fontSize: 13.5),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: Colors.black.withValues(alpha: 0.55),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      destination.duration,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Icon(
                      Icons.route_rounded,
                      size: 16,
                      color: Colors.black.withValues(alpha: 0.55),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${destination.distanceKm} km',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    FilledButton.tonal(
                      onPressed: onStartTrip,
                      child: const Text('Start Trip'),
                    ),
                  ],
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

class _TravelOption {
  final String label;
  final IconData icon;
  final Color color;

  const _TravelOption({
    required this.label,
    required this.icon,
    required this.color,
  });
}

class _PopularDestination {
  final String name;
  final String region;
  final String category;
  final int distanceKm;
  final String duration;
  final String rating;
  final String highlight;
  final List<Color> colors;
  final IconData icon;

  const _PopularDestination({
    required this.name,
    required this.region,
    required this.category,
    required this.distanceKm,
    required this.duration,
    required this.rating,
    required this.highlight,
    required this.colors,
    required this.icon,
  });
}
