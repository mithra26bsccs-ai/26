import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _kName = 'profile_name';
  static const _kEmail = 'profile_email';
  static const _kCity = 'profile_city';
  static const _kBio = 'profile_bio';
  static const _kColor = 'profile_color';

  String _name = 'Maya Lin';
  String _email = 'maya.lin@roadtrippals.app';
  String _city = 'San Francisco, CA';
  String _bio = 'Chasing coastal sunsets, national parks, and great roadside coffee.';
  int _avatarColor = 0xFF0F4C5C;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _name = prefs.getString(_kName) ?? _name;
      _email = prefs.getString(_kEmail) ?? _email;
      _city = prefs.getString(_kCity) ?? _city;
      _bio = prefs.getString(_kBio) ?? _bio;
      _avatarColor = prefs.getInt(_kColor) ?? _avatarColor;
    });
  }

  Future<void> _saveProfile({
    required String name,
    required String email,
    required String city,
    required String bio,
    required int color,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName, name);
    await prefs.setString(_kEmail, email);
    await prefs.setString(_kCity, city);
    await prefs.setString(_kBio, bio);
    await prefs.setInt(_kColor, color);
    if (!mounted) return;
    setState(() {
      _name = name;
      _email = email;
      _city = city;
      _bio = bio;
      _avatarColor = color;
    });
  }

  String get _initials {
    final parts = _name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Future<void> _showEditSheet() async {
    final nameCtrl = TextEditingController(text: _name);
    final emailCtrl = TextEditingController(text: _email);
    final cityCtrl = TextEditingController(text: _city);
    final bioCtrl = TextEditingController(text: _bio);
    var selectedColor = _avatarColor;

    const palette = [
      0xFF0F4C5C,
      0xFFE36414,
      0xFF2A9D8F,
      0xFF8338EC,
      0xFF9A031E,
    ];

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
                  'Edit Profile',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Profile Picture Color',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: palette.map((c) {
                    final isSelected = selectedColor == c;
                    return GestureDetector(
                      onTap: () => setModalState(() => selectedColor = c),
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: Colors.black, width: 2.5)
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 18,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: cityCtrl,
                  decoration: const InputDecoration(labelText: 'Home City'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bioCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Travel Bio'),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      await _saveProfile(
                        name: nameCtrl.text.trim().isEmpty
                            ? _name
                            : nameCtrl.text.trim(),
                        email: emailCtrl.text.trim().isEmpty
                            ? _email
                            : emailCtrl.text.trim(),
                        city: cityCtrl.text.trim().isEmpty
                            ? _city
                            : cityCtrl.text.trim(),
                        bio: bioCtrl.text.trim(),
                        color: selectedColor,
                      );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Text('Save Changes'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Row(
              children: [
                const Text(
                  'Profile',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const Spacer(),
                FilledButton.tonalIcon(
                  onPressed: _showEditSheet,
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('Edit'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: Color(_avatarColor),
                    child: Text(
                      _initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _city,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailRow(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: _email,
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      icon: Icons.location_on_outlined,
                      label: 'Home Base',
                      value: _city,
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      icon: Icons.auto_awesome_outlined,
                      label: 'Travel Bio',
                      value: _bio.isEmpty ? 'No bio added yet' : _bio,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: AppTheme.primaryTeal.withValues(alpha: 0.08),
              child: ListTile(
                leading: const Icon(
                  Icons.directions_car_filled_rounded,
                  color: AppTheme.primaryTeal,
                ),
                title: const Text(
                  'Road Tripper Status',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Ready for the next adventure'),
                trailing: const Icon(Icons.verified_rounded,
                    color: AppTheme.sunsetOrange),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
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
                label,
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
                  fontSize: 14.5,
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
