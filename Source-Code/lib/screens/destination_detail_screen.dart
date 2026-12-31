import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class DestinationReview {
  final String reviewer;
  final int rating;
  final String comment;
  final String dateLabel;

  const DestinationReview({
    required this.reviewer,
    required this.rating,
    required this.comment,
    required this.dateLabel,
  });

  Map<String, dynamic> toJson() => {
        'reviewer': reviewer,
        'rating': rating,
        'comment': comment,
        'dateLabel': dateLabel,
      };

  factory DestinationReview.fromJson(Map<String, dynamic> json) =>
      DestinationReview(
        reviewer: json['reviewer'] as String,
        rating: json['rating'] as int,
        comment: json['comment'] as String,
        dateLabel: json['dateLabel'] as String,
      );
}

class DestinationDetailData {
  final String name;
  final String region;
  final String category;
  final int distanceKm;
  final String duration;
  final String rating;
  final String description;
  final List<Color> colors;
  final IconData icon;
  final List<String> attractions;
  final String bestTimeToVisit;
  final String roadTips;
  final String permitInfo;
  final String temperature;
  final String weatherCondition;
  final IconData weatherIcon;

  const DestinationDetailData({
    required this.name,
    required this.region,
    required this.category,
    required this.distanceKm,
    required this.duration,
    required this.rating,
    required this.description,
    required this.colors,
    required this.icon,
    required this.attractions,
    required this.bestTimeToVisit,
    required this.roadTips,
    required this.permitInfo,
    this.temperature = '22°C / 72°F',
    this.weatherCondition = 'Sunny & Clear',
    this.weatherIcon = Icons.wb_sunny_rounded,
  });
}

class DestinationDetailScreen extends StatefulWidget {
  final DestinationDetailData destination;
  final VoidCallback onStartTrip;

  const DestinationDetailScreen({
    super.key,
    required this.destination,
    required this.onStartTrip,
  });

  @override
  State<DestinationDetailScreen> createState() =>
      _DestinationDetailScreenState();
}

class _DestinationDetailScreenState extends State<DestinationDetailScreen> {
  List<DestinationReview> _reviews = [];

  String get _storageKey => 'dest_reviews_${widget.destination.name}';

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        if (!mounted) return;
        setState(() {
          _reviews = decoded
              .map((e) => DestinationReview.fromJson(e as Map<String, dynamic>))
              .toList();
        });
        return;
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _reviews = [
        const DestinationReview(
          reviewer: 'Elena R.',
          rating: 5,
          comment: 'Unforgettable views and super smooth roads!',
          dateLabel: '2 days ago',
        ),
        const DestinationReview(
          reviewer: 'Marcus C.',
          rating: 4,
          comment: 'Great stops along the way. Start early to beat traffic.',
          dateLabel: 'Last week',
        ),
      ];
    });
    await _persistReviews();
  }

  Future<void> _persistReviews() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_reviews.map((r) => r.toJson()).toList()),
    );
  }

  Future<void> _showWriteReviewSheet() async {
    final nameCtrl = TextEditingController(text: 'You');
    final commentCtrl = TextEditingController();
    int selectedRating = 5;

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
                'Write a Review',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return IconButton(
                    onPressed: () => setModalState(() => selectedRating = star),
                    icon: Icon(
                      star <= selectedRating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: AppTheme.warmAmber,
                      size: 32,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Your Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Your Feedback',
                  hintText: 'Share road tips, favorite stops, or highlights...',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final comment = commentCtrl.text.trim();
                    if (comment.isEmpty) return;
                    final newReview = DestinationReview(
                      reviewer: nameCtrl.text.trim().isEmpty
                          ? 'Traveller'
                          : nameCtrl.text.trim(),
                      rating: selectedRating,
                      comment: comment,
                      dateLabel: 'Just now',
                    );
                    setState(() => _reviews.insert(0, newReview));
                    await _persistReviews();
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Submit Review'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                destination.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: destination.colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(
                        destination.icon,
                        size: 96,
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                    ),
                    Positioned(
                      right: 16,
                      bottom: 52,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.28),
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
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 18,
                      color: AppTheme.sunsetOrange,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      destination.region,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                    const Spacer(),
                    Chip(label: Text('${destination.distanceKm} km')),
                    const SizedBox(width: 6),
                    Chip(label: Text(destination.duration)),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  color: AppTheme.primaryTeal.withValues(alpha: 0.08),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor:
                              AppTheme.warmAmber.withValues(alpha: 0.20),
                          child: Icon(
                            destination.weatherIcon,
                            color: AppTheme.sunsetOrange,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Current Weather',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                destination.weatherCondition,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          destination.temperature,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.primaryTeal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'About This Route',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  destination.description,
                  style: const TextStyle(fontSize: 14.5, height: 1.45),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Scenic Photo Highlights',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 110,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: destination.attractions.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final spot = destination.attractions[index];
                      return Container(
                        width: 170,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              destination.colors.first,
                              destination.colors.last.withValues(alpha: 0.85),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(
                              Icons.photo_camera_rounded,
                              color: Colors.white70,
                              size: 22,
                            ),
                            Text(
                              spot,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Top Attractions',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                for (final attr in destination.attractions)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            AppTheme.primaryTeal.withValues(alpha: 0.12),
                        child: const Icon(
                          Icons.place_rounded,
                          color: AppTheme.primaryTeal,
                        ),
                      ),
                      title: Text(
                        attr,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                const Text(
                  'Important Travel Information',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _InfoRow(
                          icon: Icons.wb_sunny_outlined,
                          title: 'Best Time to Visit',
                          value: destination.bestTimeToVisit,
                        ),
                        const Divider(height: 22),
                        _InfoRow(
                          icon: Icons.directions_car_outlined,
                          title: 'Road & Fuel Tips',
                          value: destination.roadTips,
                        ),
                        const Divider(height: 22),
                        _InfoRow(
                          icon: Icons.badge_outlined,
                          title: 'Permits & Passes',
                          value: destination.permitInfo,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Reviews & Ratings',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    TextButton.icon(
                      onPressed: _showWriteReviewSheet,
                      icon: const Icon(Icons.rate_review_outlined, size: 18),
                      label: const Text('Write Review'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final rev in _reviews) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                rev.reviewer,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                children: List.generate(
                                  5,
                                  (i) => Icon(
                                    i < rev.rating
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    color: AppTheme.warmAmber,
                                    size: 16,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                rev.dateLabel,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            rev.comment,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ]),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onStartTrip,
        icon: const Icon(Icons.add_road_rounded),
        label: const Text('Start This Trip'),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryTeal),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
