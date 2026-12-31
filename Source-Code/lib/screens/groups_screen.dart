import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import 'group_chat_screen.dart';

class GroupMember {
  final String name;
  final String role;

  const GroupMember({required this.name, required this.role});

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Map<String, dynamic> toJson() => {'name': name, 'role': role};

  factory GroupMember.fromJson(Map<String, dynamic> json) => GroupMember(
        name: json['name'] as String,
        role: json['role'] as String,
      );
}

class TravelGroup {
  final String id;
  final String name;
  final String description;
  final int colorValue;
  final List<GroupMember> members;
  final String upcomingTrip;
  final String tripDates;
  final String meetingPoint;

  const TravelGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.colorValue,
    required this.members,
    this.upcomingTrip = 'Weekend Scenic Drive',
    this.tripDates = 'Flexible Dates',
    this.meetingPoint = 'City Center',
  });

  bool get isJoined => members.any((m) => m.name == 'You');

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'colorValue': colorValue,
        'members': members.map((m) => m.toJson()).toList(),
        'upcomingTrip': upcomingTrip,
        'tripDates': tripDates,
        'meetingPoint': meetingPoint,
      };

  factory TravelGroup.fromJson(Map<String, dynamic> json) => TravelGroup(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        colorValue: json['colorValue'] as int,
        members: (json['members'] as List)
            .map((e) => GroupMember.fromJson(e as Map<String, dynamic>))
            .toList(),
        upcomingTrip: (json['upcomingTrip'] as String?) ?? 'Weekend Scenic Drive',
        tripDates: (json['tripDates'] as String?) ?? 'Flexible Dates',
        meetingPoint: (json['meetingPoint'] as String?) ?? 'City Center',
      );
}

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  static const _storageKey = 'road_trip_pals_groups_v1';
  List<TravelGroup> _groups = [];

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        if (!mounted) return;
        setState(() {
          _groups = decoded
              .map((e) => TravelGroup.fromJson(e as Map<String, dynamic>))
              .toList();
        });
        return;
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _groups = _seedGroups();
    });
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_groups.map((g) => g.toJson()).toList()),
    );
  }

  List<TravelGroup> _seedGroups() => const [
        TravelGroup(
          id: 'g1',
          name: 'West Coast Cruisers',
          description: 'Weekend coastal drives, coffee stops, and sunset views.',
          colorValue: 0xFF0F4C5C,
          upcomingTrip: 'San Francisco → Big Sur → Monterey',
          tripDates: 'May 14 – May 17',
          meetingPoint: 'Golden Gate Vista Point',
          members: [
            GroupMember(name: 'Maya Lin', role: 'Organizer & Driver'),
            GroupMember(name: 'Leo Vance', role: 'Navigator'),
            GroupMember(name: 'Samira Patel', role: 'DJ & Snacks'),
          ],
        ),
        TravelGroup(
          id: 'g2',
          name: 'National Park Explorers',
          description: 'Camping, trailheads, and stargazing across the parks.',
          colorValue: 0xFFE36414,
          upcomingTrip: 'Zion → Bryce Canyon Loop',
          tripDates: 'Jun 6 – Jun 9',
          meetingPoint: 'Springdale Visitor Center',
          members: [
            GroupMember(name: 'Priya Nair', role: 'Camp Lead'),
            GroupMember(name: 'Noah Brooks', role: 'Photographer'),
          ],
        ),
      ];

  Future<void> _showCreateGroupSheet() async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final memberNameCtrl = TextEditingController();
    final memberRoleCtrl = TextEditingController(text: 'Member');
    final members = <GroupMember>[
      const GroupMember(name: 'You', role: 'Group Admin'),
    ];
    const palette = [0xFF0F4C5C, 0xFFE36414, 0xFF2A9D8F, 0xFF8338EC];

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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Create Travel Group',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Group Name',
                    hintText: 'e.g. Desert Canyon Crew',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'What kind of trips does this group take?',
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Add Members',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: memberNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Name',
                          hintText: 'Alex Rivera',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: memberRoleCtrl,
                        decoration: const InputDecoration(labelText: 'Role'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      onPressed: () {
                        final mName = memberNameCtrl.text.trim();
                        if (mName.isEmpty) return;
                        setModalState(() {
                          members.add(
                            GroupMember(
                              name: mName,
                              role: memberRoleCtrl.text.trim().isEmpty
                                  ? 'Member'
                                  : memberRoleCtrl.text.trim(),
                            ),
                          );
                          memberNameCtrl.clear();
                        });
                      },
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: members
                      .map(
                        (m) => Chip(
                          label: Text('${m.name} (${m.role})'),
                          onDeleted: m.name == 'You'
                              ? null
                              : () => setModalState(() => members.remove(m)),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      final gName = nameCtrl.text.trim();
                      if (gName.isEmpty) return;
                      final newGroup = TravelGroup(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        name: gName,
                        description: descCtrl.text.trim().isEmpty
                            ? 'Ready for the next road trip!'
                            : descCtrl.text.trim(),
                        colorValue: palette[_groups.length % palette.length],
                        members: List.of(members),
                      );
                      setState(() => _groups.insert(0, newGroup));
                      await _persist();
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Text('Create Group'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showGroupDetailsAndJoin(int index) async {
    final group = _groups[index];
    final color = Color(group.colorValue);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.14),
                  child: Icon(Icons.groups_rounded, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    group.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(group.description, style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Upcoming Trip Details',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.route_rounded, size: 16, color: color),
                      const SizedBox(width: 8),
                      Expanded(child: Text(group.upcomingTrip)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.date_range_rounded, size: 16, color: color),
                      const SizedBox(width: 8),
                      Text(group.tripDates),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.location_on_rounded, size: 16, color: color),
                      const SizedBox(width: 8),
                      Expanded(child: Text('Meet at: ${group.meetingPoint}')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: group.isJoined
                    ? null
                    : () async {
                        final updated = TravelGroup(
                          id: group.id,
                          name: group.name,
                          description: group.description,
                          colorValue: group.colorValue,
                          upcomingTrip: group.upcomingTrip,
                          tripDates: group.tripDates,
                          meetingPoint: group.meetingPoint,
                          members: [
                            ...group.members,
                            const GroupMember(name: 'You', role: 'Member'),
                          ],
                        );
                        setState(() => _groups[index] = updated);
                        await _persist();
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Joined ${group.name}!')),
                          );
                        }
                      },
                icon: Icon(
                  group.isJoined
                      ? Icons.check_circle_rounded
                      : Icons.group_add_rounded,
                ),
                label: Text(
                  group.isJoined ? 'Already Joined' : 'Join Group & Trip',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Travel Groups',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Organize your road trip crews and member roles.',
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
              sliver: SliverList.separated(
                itemCount: _groups.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final group = _groups[index];
                  final color = Color(group.colorValue);
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: color.withValues(alpha: 0.14),
                                child: Icon(Icons.groups_rounded, color: color),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      group.name,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      '${group.members.length} members',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton.outlined(
                                tooltip: 'Group Chat',
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          GroupChatScreen(group: group),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 6),
                              FilledButton.tonal(
                                onPressed: () => _showGroupDetailsAndJoin(index),
                                child: Text(
                                  group.isJoined ? 'Joined' : 'Join Trip',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            group.description,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: group.members
                                .map(
                                  (m) => Chip(
                                    avatar: CircleAvatar(
                                      backgroundColor: color,
                                      child: Text(
                                        m.initials,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    label: Text('${m.name} • ${m.role}'),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateGroupSheet,
        backgroundColor: AppTheme.sunsetOrange,
        icon: const Icon(Icons.group_add_rounded),
        label: const Text('New Group'),
      ),
    );
  }
}
