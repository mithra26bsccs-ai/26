import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TravelBuddiesScreen extends StatefulWidget {
  const TravelBuddiesScreen({super.key});

  @override
  State<TravelBuddiesScreen> createState() => _TravelBuddiesScreenState();
}

class _TravelBuddiesScreenState extends State<TravelBuddiesScreen> {
  String _selectedInterest = 'All';
  final Set<String> _connectedIds = {};

  static const List<String> _interestFilters = [
    'All',
    'Scenic Drives',
    'Camping',
    'Foodie',
    'Photography',
    'Coastal',
  ];

  static const List<_TravelBuddy> _buddies = [
    _TravelBuddy(
      id: 'b1',
      name: 'Elena Rostova',
      city: 'Seattle, WA',
      avatarColor: 0xFF0F4C5C,
      bio: 'Always down for sunrise hikes and coastal highway playlists.',
      interests: ['Scenic Drives', 'Photography', 'Coastal'],
      preferredDestinations: ['Pacific Coast Highway', 'Olympic Peninsula'],
    ),
    _TravelBuddy(
      id: 'b2',
      name: 'Marcus Cole',
      city: 'Austin, TX',
      avatarColor: 0xFFE36414,
      bio: 'Hunting the best roadside BBQ, tacos, and live music stops.',
      interests: ['Foodie', 'Scenic Drives'],
      preferredDestinations: ['Texas Hill Country', 'Route 66'],
    ),
    _TravelBuddy(
      id: 'b3',
      name: 'Priya Nair',
      city: 'Denver, CO',
      avatarColor: 0xFF2A9D8F,
      bio: 'Weekend camper with a roof-top tent and extra camp stove.',
      interests: ['Camping', 'Photography'],
      preferredDestinations: ['Moab, UT', 'Banff National Park'],
    ),
    _TravelBuddy(
      id: 'b4',
      name: 'Lucas Meyer',
      city: 'Portland, OR',
      avatarColor: 0xFF8338EC,
      bio: 'Slow-traveler who loves national parks and small-town diners.',
      interests: ['Coastal', 'Camping', 'Foodie'],
      preferredDestinations: ['Oregon Coast', 'Crater Lake'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedInterest == 'All'
        ? _buddies
        : _buddies
            .where((b) => b.interests.contains(_selectedInterest))
            .toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Travel Buddies',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Discover fellow road trippers by interests & destinations.',
                      style: TextStyle(fontSize: 13, color: Colors.black54),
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
                  itemCount: _interestFilters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final label = _interestFilters[index];
                    final selected = _selectedInterest == label;
                    return ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedInterest = label),
                    );
                  },
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
              sliver: SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final buddy = filtered[index];
                  final isConnected = _connectedIds.contains(buddy.id);
                  return _BuddyCard(
                    buddy: buddy,
                    isConnected: isConnected,
                    onToggleConnect: () {
                      setState(() {
                        if (isConnected) {
                          _connectedIds.remove(buddy.id);
                        } else {
                          _connectedIds.add(buddy.id);
                        }
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isConnected
                                ? 'Removed ${buddy.name} from your buddies'
                                : 'Sent a wave to ${buddy.name}!',
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BuddyCard extends StatelessWidget {
  final _TravelBuddy buddy;
  final bool isConnected;
  final VoidCallback onToggleConnect;

  const _BuddyCard({
    required this.buddy,
    required this.isConnected,
    required this.onToggleConnect,
  });

  String get _initials {
    final parts = buddy.name.split(' ');
    if (parts.length < 2) return buddy.name.substring(0, 1);
    return '${parts.first[0]}${parts.last[0]}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(buddy.avatarColor),
                  child: Text(
                    _initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        buddy.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        buddy.city,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: onToggleConnect,
                  icon: Icon(
                    isConnected
                        ? Icons.check_rounded
                        : Icons.waving_hand_rounded,
                    size: 16,
                  ),
                  label: Text(isConnected ? 'Connected' : 'Connect'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(buddy.bio, style: const TextStyle(fontSize: 13.5)),
            const SizedBox(height: 12),
            const Text(
              'Interests',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: buddy.interests
                  .map(
                    (interest) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryTeal.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        interest,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryTeal,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            const Text(
              'Preferred Destinations',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              children: buddy.preferredDestinations
                  .map(
                    (dest) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 14,
                          color: AppTheme.sunsetOrange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          dest,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _TravelBuddy {
  final String id;
  final String name;
  final String city;
  final int avatarColor;
  final String bio;
  final List<String> interests;
  final List<String> preferredDestinations;

  const _TravelBuddy({
    required this.id,
    required this.name,
    required this.city,
    required this.avatarColor,
    required this.bio,
    required this.interests,
    required this.preferredDestinations,
  });
}
